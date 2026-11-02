import BitFoundation
import Combine
import CryptoKit
import Foundation
import Security

/// Encrypted on-device history of private conversations, as the Android client keeps it.
///
/// Conversations keyed by a stable identity (Noise key or geohash DM key) are sealed with
/// AES-GCM into Application Support. The key is a random 256-bit value in the keychain,
/// readable after first unlock on this device only. Ephemeral peer IDs mean nothing after a
/// restart, so their mirrors are not kept. A panic wipe deletes both the file and the key.
@MainActor
final class BrandPrivateArchive {
    static let shared = BrandPrivateArchive()

    private struct Entry: Codable {
        let peerID: PeerID
        let messages: [BitchatMessage]
    }

    private let keyAccount = "passmot.private-history-key"
    private var store: ConversationStore?
    private var cancellable: AnyCancellable?
    private var pendingSave: DispatchWorkItem?
    private var isRestoring = false

    /// Restores saved conversations into the store, then saves after each direct-chat change.
    func attach(to store: ConversationStore) {
        self.store = store
        restore(into: store)
        cancellable = store.changes.sink { [weak self] change in
            guard let self, !self.isRestoring, Self.isDirect(change) else { return }
            self.scheduleSave()
        }
    }

    /// Writes immediately, e.g. when the app moves to the background.
    func saveNow() {
        pendingSave?.cancel()
        pendingSave = nil
        guard let store else { return }
        let entries = store.conversationsByID.compactMap { id, conversation -> Entry? in
            guard case .direct(let handle) = id else { return nil }
            let peerID = handle.routingPeerID
            guard !peerID.isGroup, peerID.isNoiseKeyHex || peerID.isGeoDM,
                  !conversation.messages.isEmpty else { return nil }
            return Entry(peerID: peerID, messages: conversation.messages)
        }
        guard let url = Self.fileURL() else { return }
        guard !entries.isEmpty else {
            try? FileManager.default.removeItem(at: url)
            return
        }
        do {
            let plain = try JSONEncoder().encode(entries)
            let sealed = try AES.GCM.seal(plain, using: try key(createIfMissing: true))
            guard let combined = sealed.combined else { return }
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try combined.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            // History is a convenience: a failed write must never disturb messaging.
        }
    }

    /// Deletes the saved history and its key.
    func wipe() {
        pendingSave?.cancel()
        pendingSave = nil
        if let url = Self.fileURL() {
            try? FileManager.default.removeItem(at: url)
        }
        SecItemDelete(keyQuery() as CFDictionary)
    }

    private func scheduleSave() {
        pendingSave?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.saveNow() }
        pendingSave = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: work)
    }

    private func restore(into store: ConversationStore) {
        guard let url = Self.fileURL(),
              let combined = try? Data(contentsOf: url),
              let key = try? key(createIfMissing: false),
              let box = try? AES.GCM.SealedBox(combined: combined),
              let plain = try? AES.GCM.open(box, using: key),
              let entries = try? JSONDecoder().decode([Entry].self, from: plain) else { return }
        isRestoring = true
        defer { isRestoring = false }
        for entry in entries {
            let id = ConversationID.directPeer(entry.peerID)
            for message in entry.messages {
                store.append(message, to: id)
            }
        }
    }

    private static func isDirect(_ change: ConversationChange) -> Bool {
        let id: ConversationID
        switch change {
        case .appended(let changed, _), .updated(let changed, _), .statusChanged(let changed, _, _),
             .messageRemoved(let changed, _), .cleared(let changed), .removed(let changed),
             .unreadChanged(let changed, _):
            id = changed
        case .migrated:
            return true
        }
        if case .direct = id { return true }
        return false
    }

    private static func fileURL() -> URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("passmot", isDirectory: true)
            .appendingPathComponent("private-history.sealed")
    }

    private func keyQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: BrandConfig.keychainService,
            kSecAttrAccount as String: keyAccount,
        ]
    }

    private func key(createIfMissing: Bool) throws -> SymmetricKey {
        var query = keyQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        if SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data {
            return SymmetricKey(data: data)
        }
        guard createIfMissing else { throw CocoaError(.fileReadNoPermission) }
        let key = SymmetricKey(size: .bits256)
        var add = keyQuery()
        add[kSecValueData as String] = key.withUnsafeBytes { Data($0) }
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(add as CFDictionary, nil)
        guard status == errSecSuccess else { throw CocoaError(.fileWriteNoPermission) }
        return key
    }
}
