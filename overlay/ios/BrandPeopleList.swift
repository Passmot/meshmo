import BitFoundation
import SwiftUI

/// People in range, in the Passmot style: note, name, how they are reached and a write button.
/// Long press keeps the upstream actions (fingerprint, favorite, block).
struct BrandPeopleList: View {
    @EnvironmentObject private var peerListModel: PeerListModel
    @ThemedPalette private var palette

    let onWrite: (PeerID) -> Void
    let onToggleFavorite: (PeerID) -> Void
    let onShowFingerprint: (PeerID) -> Void
    let onToggleBlock: (MeshPeerRow) -> Void

    private let forest = Color(red: 23/255, green: 75/255, blue: 60/255)

    var body: some View {
        let people = peerListModel.meshRows.filter { !$0.isMe }
        VStack(alignment: .leading, spacing: 0) {
            Text("brand.people.section", tableName: "Brand")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(palette.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 6)
            if people.isEmpty {
                Text("brand.home.nobody", tableName: "Brand")
                    .font(.body)
                    .foregroundColor(palette.secondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            ForEach(people) { peer in
                row(peer)
            }
        }
    }

    private func status(_ peer: MeshPeerRow) -> (String, Color) {
        if peer.isConnected { return (String(localized: "brand.people.direct", table: "Brand"), Color(red: 46/255, green: 139/255, blue: 87/255)) }
        if peer.isReachable { return (String(localized: "brand.people.relayed", table: "Brand"), Color(red: 184/255, green: 180/255, blue: 159/255)) }
        if peer.isMutualFavorite { return (String(localized: "brand.dm.status_internet", table: "Brand"), Color(red: 126/255, green: 63/255, blue: 209/255)) }
        return (String(localized: "brand.dm.status_out_of_range", table: "Brand"), Color(red: 184/255, green: 180/255, blue: 159/255))
    }

    private func row(_ peer: MeshPeerRow) -> some View {
        let (label, dot) = status(peer)
        return HStack(spacing: 12) {
            BrandNoteView(name: peer.displayName, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(verbatim: peer.displayName)
                        .font(.system(size: 16, weight: peer.hasUnread ? .heavy : .semibold))
                        .foregroundColor(palette.primary)
                        .lineLimit(1)
                    if peer.isFavorite {
                        Image(systemName: "star.fill").font(.system(size: 11)).foregroundColor(Color(red: 156/255, green: 79/255, blue: 29/255))
                    }
                    if peer.isBlocked {
                        Image(systemName: "nosign").font(.system(size: 11)).foregroundColor(.red)
                    }
                }
                HStack(spacing: 6) {
                    Circle().fill(dot).frame(width: 8, height: 8)
                    Text(label)
                        .font(.system(size: 13))
                        .foregroundColor(palette.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 4)
            Button { onWrite(peer.peerID) } label: {
                Text("brand.home.write", tableName: "Brand")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(forest)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 36)
                    .overlay(Capsule().stroke(forest, lineWidth: 1.5))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .onTapGesture { onWrite(peer.peerID) }
        .contextMenu {
            Button { onShowFingerprint(peer.peerID) } label: {
                Label(String(localized: "mesh_peers.action.fingerprint", comment: "Context menu action that shows a peer's fingerprint/verification screen"), systemImage: "checkmark.seal")
            }
            Button { onToggleFavorite(peer.peerID) } label: {
                Label(
                    peer.isFavorite
                        ? String(localized: "content.accessibility.remove_favorite", comment: "Accessibility label to remove a favorite")
                        : String(localized: "content.accessibility.add_favorite", comment: "Accessibility label to add a favorite"),
                    systemImage: peer.isFavorite ? "star.slash" : "star"
                )
            }
            Button(role: peer.isBlocked ? nil : .destructive) { onToggleBlock(peer) } label: {
                Label(
                    peer.isBlocked
                        ? String(localized: "geohash_people.action.unblock", comment: "Context menu action to unblock a person")
                        : String(localized: "geohash_people.action.block", comment: "Context menu action to block a person"),
                    systemImage: "nosign"
                )
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
