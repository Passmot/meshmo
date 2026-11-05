import Foundation
import Security
import XCTest
@testable import bitchat

@MainActor
final class BrandReliabilityTests: XCTestCase {
    func testStalePeersCannotHideDisabledOrDeniedBluetooth() {
        XCTAssertEqual(BrandRadioState.resolve(available: true, authorized: false, enabled: true, peers: 4), .denied)
        XCTAssertEqual(BrandRadioState.resolve(available: true, authorized: true, enabled: false, peers: 4), .off)
        XCTAssertEqual(BrandRadioState.resolve(available: true, authorized: true, enabled: nil, peers: 4), .starting)
        XCTAssertEqual(BrandRadioState.resolve(available: true, authorized: true, enabled: true, peers: 0), .ready)
        XCTAssertEqual(BrandRadioState.resolve(available: true, authorized: true, enabled: true, peers: 1), .peers)
    }

    func testEncryptionDoesNotHideOfflinePeer() {
        XCTAssertEqual(BrandConnectionState.privateStatus(route: .offline, secured: true), "brand.dm.status.encrypted_offline")
        XCTAssertEqual(BrandConnectionState.privateStatus(route: .offline, secured: false, connecting: true), "brand.dm.status_out_of_range")
        XCTAssertEqual(BrandConnectionState.privateStatus(route: .nearby, secured: false, connecting: true), "brand.dm.status_connecting")
        XCTAssertEqual(BrandConnectionState.privateStatus(route: .internet, secured: false), "brand.dm.status_internet")
    }

    private func service() -> String { "fr.passmot.tests.history.\(UUID().uuidString)" }

    func testHistoryEncryptionRoundTripAndTampering() throws {
        let cipher = BrandHistoryCipher(service: service())
        defer { cipher.destroyKey() }
        let payload = Data("private-test-message".utf8)
        let aad = Data("message:test-id".utf8)
        let envelope = try cipher.encrypt(payload, associatedData: aad)
        XCTAssertNotEqual(envelope, payload)
        XCTAssertNil(envelope.range(of: payload))
        XCTAssertEqual(try cipher.decrypt(envelope, associatedData: aad), payload)
        XCTAssertThrowsError(try cipher.decrypt(envelope, associatedData: Data("message:other-id".utf8)))
        var damaged = envelope
        damaged[damaged.count - 1] ^= 1
        XCTAssertThrowsError(try cipher.decrypt(damaged, associatedData: aad))
    }

    func testMissingKeyCannotDecryptAndWipeInvalidatesOldCiphertext() throws {
        let name = service()
        let cipher = BrandHistoryCipher(service: name)
        defer { cipher.destroyKey() }
        let envelope = try cipher.encrypt(Data("fixture".utf8), associatedData: Data())
        cipher.destroyKey()
        XCTAssertThrowsError(try BrandHistoryCipher(service: name).decrypt(envelope, associatedData: Data()))
        _ = try cipher.encrypt(Data("new fixture".utf8), associatedData: Data())
        XCTAssertThrowsError(try cipher.decrypt(envelope, associatedData: Data()))
    }

    func testCorruptStoredKeyIsNotReplaced() throws {
        let name = service()
        let cipher = BrandHistoryCipher(service: name)
        defer { cipher.destroyKey() }
        let corrupt = Data("not-a-key".utf8)
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: name,
            kSecAttrAccount as String: "passmot.private-history-key",
            kSecValueData as String: corrupt,
        ]
        XCTAssertEqual(SecItemAdd(query as CFDictionary, nil), errSecSuccess)
        XCTAssertThrowsError(try cipher.encrypt(Data("fixture".utf8), associatedData: Data()))
        query.removeValue(forKey: kSecValueData as String)
        query[kSecReturnData as String] = true
        var result: AnyObject?
        XCTAssertEqual(SecItemCopyMatching(query as CFDictionary, &result), errSecSuccess)
        XCTAssertEqual(result as? Data, corrupt)
    }

    func testDatabaseReopenUnreadUpdateAndDeletion() throws {
        let name = service()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("passmot-test-\(UUID().uuidString)/history.db")
        let first = BrandHistoryDatabase(url: url, cipher: BrandHistoryCipher(service: name))
        first.upsert(messageID: "m1", conversationID: "peer-a", sentAt: 1, payload: Data("original".utf8))
        first.upsert(messageID: "m1", conversationID: "peer-a", sentAt: 1, payload: Data("updated".utf8))
        first.setUnread(true, conversationID: "peer-a")
        first.close()
        let restored = BrandHistoryDatabase(url: url, cipher: BrandHistoryCipher(service: name))
        defer { restored.destroy() }
        let saved = restored.loadAll()
        XCTAssertEqual(saved.count, 1)
        XCTAssertEqual(saved.first?.payloads, [Data("updated".utf8)])
        XCTAssertEqual(saved.first?.isUnread, true)
        restored.deleteConversation(id: "peer-a")
        XCTAssertTrue(restored.loadAll().isEmpty)
        restored.close()
        XCTAssertTrue(restored.loadAll().isEmpty)
    }

    func testRetentionAndStableIdentityMigration() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("passmot-test-\(UUID().uuidString)/history.db")
        let db = BrandHistoryDatabase(url: url, cipher: BrandHistoryCipher(service: service()))
        defer { db.destroy() }
        for i in 0..<1_005 {
            db.upsert(messageID: "m\(i)", conversationID: "stable-peer", sentAt: Int64(i), payload: Data("message-\(i)".utf8))
        }
        let saved = db.loadAll()
        XCTAssertEqual(saved.first?.payloads.count, 1_000)
        XCTAssertEqual(saved.first?.payloads.first, Data("message-5".utf8))
        db.upsert(messageID: "m1004", conversationID: "other-stable-peer", sentAt: 1004, payload: Data("moved".utf8))
        let migrated = db.loadAll()
        XCTAssertEqual(migrated.reduce(0) { $0 + $1.payloads.count }, 1_000)
        XCTAssertEqual(migrated.first { $0.conversationID == "other-stable-peer" }?.payloads, [Data("moved".utf8)])
        db.destroy()
        XCTAssertTrue(db.loadAll().isEmpty)
    }
}
