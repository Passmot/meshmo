import BitFoundation
import SwiftUI

/// Shared switch between the Passmot home and the public room underneath it.
@MainActor
final class BrandHomeState: ObservableObject {
    static let shared = BrandHomeState()
    @Published var isPresented = true
}

/// Passmot home: who is in range and the private conversations, drawn over the public room.
/// It only reads existing models and calls the same navigation the people sheet uses.
struct BrandHomeView: View {
    @EnvironmentObject private var peerListModel: PeerListModel
    @EnvironmentObject private var privateInboxModel: PrivateInboxModel
    @EnvironmentObject private var appChromeModel: AppChromeModel
    @State private var editingName = false
    @State private var nameDraft = ""
    @Environment(\.colorScheme) private var colorScheme

    let onOpenRoom: () -> Void
    let onOpenChat: (PeerID) -> Void
    let onWrite: () -> Void
    let onOpenSettings: () -> Void

    private let forest = Color(red: 23/255, green: 75/255, blue: 60/255)
    private let ivory = Color(red: 246/255, green: 243/255, blue: 236/255)
    private let apricot = Color(red: 243/255, green: 164/255, blue: 107/255)
    private let ink = Color(red: 16/255, green: 44/255, blue: 35/255)

    private struct Row: Identifiable {
        let peerID: PeerID
        let name: String
        let preview: String
        let date: Date
        let unread: Bool
        var id: String { peerID.id }
    }

    private var rows: [Row] {
        var seen = Set<String>()
        var result: [Row] = []
        for peer in peerListModel.meshRows where !peer.isMe {
            guard let last = privateInboxModel.messages(for: peer.peerID).last else { continue }
            seen.insert(peer.peerID.id)
            result.append(Row(peerID: peer.peerID, name: peer.displayName, preview: last.content, date: last.timestamp, unread: peer.hasUnread))
        }
        for chat in peerListModel.recentChatRows where !seen.contains(chat.peerID.id) {
            let last = privateInboxModel.messages(for: chat.peerID).last
            result.append(Row(peerID: chat.peerID, name: chat.displayName, preview: last?.content ?? "", date: chat.lastActivity, unread: chat.hasUnread))
        }
        return result.sorted { $0.date > $1.date }
    }

    private var inRange: [String] {
        peerListModel.meshRows.filter { !$0.isMe && $0.isReachable }.map(\.displayName)
    }

    var body: some View {
        homeContent
            .alert(Text("brand.name.title", tableName: "Brand"), isPresented: $editingName) {
                TextField(String(localized: "brand.name.label", table: "Brand"), text: $nameDraft)
                Button(String(localized: "brand.menu.save", table: "Brand")) {
                    let name = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !name.isEmpty else { return }
                    appChromeModel.setNickname(String(name.prefix(24)))
                    appChromeModel.validateAndSaveNickname()
                }
                Button(String(localized: "brand.menu.cancel", table: "Brand"), role: .cancel) {}
            }
    }

    private var homeContent: some View {
        ZStack(alignment: .bottomTrailing) {
            (colorScheme == .dark ? Color(red: 16/255, green: 44/255, blue: 35/255) : ivory)
                .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    band
                    Text("brand.home.conversations", tableName: "Brand")
                        .font(.title2.weight(.heavy))
                        .foregroundColor(colorScheme == .dark ? ivory : forest)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .accessibilityAddTraits(.isHeader)
                    if rows.isEmpty {
                        empty
                    } else {
                        ForEach(rows) { row in
                            conversationCard(row)
                        }
                    }
                }
                .padding(.bottom, 110)
            }
            .ignoresSafeArea(edges: .top)

            Button(action: onWrite) {
                Label {
                    Text("brand.home.write", tableName: "Brand").font(.headline)
                } icon: {
                    Image(systemName: "pencil").foregroundColor(apricot)
                }
                .padding(.horizontal, 22)
                .frame(minHeight: 56)
                .foregroundColor(ivory)
                .background(Capsule().fill(forest))
                .shadow(color: ink.opacity(0.22), radius: 8, y: 4)
            }
            .padding(20)
        }
    }

    private var band: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    Image("PassmotLogoOnForest")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 42, height: 33)
                        .accessibilityHidden(true)
                    Text("brand.home.title", tableName: "Brand")
                        .font(.system(size: 26, weight: .heavy))
                        .foregroundColor(ivory)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    // Name and wipe moved here from the room header; wiping keeps its confirmation.
                    Menu {
                        Button {
                            nameDraft = appChromeModel.nickname
                            editingName = true
                        } label: {
                            Text(String(format: String(localized: "brand.menu.name", table: "Brand"), appChromeModel.nickname))
                        }
                        Button(action: onOpenSettings) {
                            Text("brand.menu.settings", tableName: "Brand")
                        }
                        Button(role: .destructive) {
                            appChromeModel.requestPanicWipe()
                        } label: {
                            Text("brand.menu.wipe", tableName: "Brand")
                        }
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(ivory)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(Text("brand.home.settings", tableName: "Brand"))
                }
                Button(action: onOpenRoom) {
                    HStack(spacing: 12) {
                        if !inRange.isEmpty {
                            ZStack(alignment: .leading) {
                                ForEach(Array(inRange.prefix(3).enumerated()), id: \.offset) { index, name in
                                    billet(name: name, variant: index + 1, size: 32)
                                        .offset(x: CGFloat(index) * 20)
                                }
                            }
                            .frame(width: CGFloat(32 + 20 * (min(inRange.count, 3) - 1)), alignment: .leading)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(inRangeTitle)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(ink)
                            Text("brand.home.open_room", tableName: "Brand")
                                .font(.system(size: 14))
                                .foregroundColor(Color(red: 74/255, green: 21/255, blue: 0))
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(ink)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(minHeight: 72)
                    .background(
                        Image("passmot_carte_portee")
                            .resizable(capInsets: EdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18), resizingMode: .stretch)
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .padding(.bottom, 8)
            .background(forest)

            Image(colorScheme == .dark ? "passmot_bandeau_bord_dark" : "passmot_bandeau_bord")
                .resizable(resizingMode: .tile)
                .frame(height: 20)
                .accessibilityHidden(true)
        }
    }

    private var inRangeTitle: String {
        let count = inRange.count
        if count == 0 { return String(localized: "brand.home.nobody", table: "Brand") }
        if count == 1 { return String(localized: "brand.home.in_range_one", table: "Brand") }
        return String.localizedStringWithFormat(String(localized: "brand.home.in_range_other", table: "Brand"), count)
    }

    private func conversationCard(_ row: Row) -> some View {
        let variant = abs(row.peerID.id.hashValue)
        return Button { onOpenChat(row.peerID) } label: {
            HStack(spacing: 14) {
                billet(name: row.name, variant: variant, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: row.name)
                        .font(.system(size: 16, weight: row.unread ? .heavy : .semibold))
                        .foregroundColor(ink)
                        .lineLimit(1)
                    Text(verbatim: row.preview)
                        .font(.system(size: 15))
                        .foregroundColor(Color(red: 83/255, green: 99/255, blue: 87/255))
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 6) {
                    Text(row.date, style: Calendar.current.isDateInToday(row.date) ? .time : .date)
                        .font(.system(size: 12, weight: row.unread ? .semibold : .regular))
                        .foregroundColor(row.unread ? Color(red: 156/255, green: 79/255, blue: 29/255) : Color(red: 111/255, green: 125/255, blue: 111/255))
                    if row.unread {
                        Circle().fill(apricot).frame(width: 12, height: 12)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: 76)
            .background(
                Image(variant % 2 == 0 ? "passmot_carte_conversation_1" : "passmot_carte_conversation_2")
                    .resizable(capInsets: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16), resizingMode: .stretch)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.vertical, 5)
    }

    /// Initial on a small torn paper note, slightly tilted like the notes in the asset pack.
    private func billet(name: String, variant: Int, size: CGFloat) -> some View {
        let color = variant % 3
        let cut = variant % 3 + 1
        let image: String
        switch color {
        case 0: image = colorScheme == .dark ? "passmot_billet_foret_\(cut)_dark" : "passmot_billet_foret_\(cut)"
        case 1: image = "passmot_billet_abricot_\(cut)"
        default: image = "passmot_billet_ivoire_\(cut)"
        }
        return ZStack {
            Image(image)
                .resizable()
                .scaledToFit()
                .rotationEffect(.degrees(variant % 2 == 0 ? -4 : 3))
            Text(verbatim: name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "?")
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundColor(color == 0 ? ivory : ink)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var empty: some View {
        VStack(spacing: 12) {
            Image("passmot_illustration_personne_a_portee")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 170)
                .accessibilityHidden(true)
            Text("brand.home.empty", tableName: "Brand")
                .font(.body)
                .foregroundColor(Color(red: 83/255, green: 99/255, blue: 87/255))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 32)
        .padding(.vertical, 16)
    }
}
