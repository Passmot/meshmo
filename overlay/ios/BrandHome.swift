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
    @EnvironmentObject private var conversationUIModel: ConversationUIModel
    @EnvironmentObject private var locationChannelsModel: LocationChannelsModel
    @ObservedObject private var pinned = BrandPinnedChats.shared
    @State private var openSwipeRowID: String?
    @State private var pendingDelete: PeerID?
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
        let isPinned: Bool
        var id: String { peerID.id }
    }

    /// Every private conversation as Android lists them: pinned first, then newest first.
    private var rows: [Row] {
        let all = unpinnedOrderRows
        let pinnedRows = all.filter(\.isPinned)
        return pinnedRows + all.filter { !$0.isPinned }
    }

    /// Every private conversation, newest first.
    private var unpinnedOrderRows: [Row] {
        peerListModel.allChatRows.map { chat in
            let messages = privateInboxModel.messages(for: chat.peerID)
            // After a restart bitchat may not know the name of a restored chat yet; the
            // person's own last message still carries it.
            var name = chat.displayName
            if BrandNoteView.isDefaultName(name),
               let theirs = messages.last(where: { $0.sender != appChromeModel.nickname && $0.sender != "system" }) {
                name = theirs.sender
            }
            let isPinned = pinned.isPinned(peerListModel.brandIdentityKey(for: chat.peerID))
            return Row(peerID: chat.peerID, name: name, preview: messages.last.map(preview(of:)) ?? "", date: chat.lastActivity, unread: chat.hasUnread, isPinned: isPinned)
        }
    }

    /// Media messages carry a file reference as content; name the kind of message instead.
    private func preview(of message: BitchatMessage) -> String {
        switch conversationUIModel.mediaAttachment(for: message) {
        case .voice: return String(localized: "brand.preview.voice", table: "Brand")
        case .image: return String(localized: "brand.preview.photo", table: "Brand")
        case nil: return message.content
        }
    }

    var body: some View {
        homeContent
            .confirmationDialog(
                Text("brand.action.delete_title", tableName: "Brand"),
                isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
                titleVisibility: .visible
            ) {
                Button(String(localized: "brand.action.delete", table: "Brand"), role: .destructive) {
                    if let peerID = pendingDelete {
                        let key = peerListModel.brandIdentityKey(for: peerID)
                        if pinned.isPinned(key) { pinned.toggle(key) }
                        peerListModel.brandDeleteChat(with: peerID)
                    }
                    pendingDelete = nil
                }
                Button(String(localized: "brand.menu.cancel", table: "Brand"), role: .cancel) { pendingDelete = nil }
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
                        ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                            conversationRow(row, showDivider: index < rows.count - 1)
                        }
                    }
                    rooms
                }
                .padding(.bottom, 110)
            }
            .ignoresSafeArea(edges: .top)

            Button(action: onWrite) {
                Label {
                    Text("brand.home.write", tableName: "Brand").font(.headline)
                } icon: {
                    Image(systemName: "pencil")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(apricot)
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
                        // Three quick taps on the logo wipe everything at once.
                        .onTapGesture(count: 3) { appChromeModel.panicClearAllData() }
                        .accessibilityHidden(true)
                    Text("brand.home.title", tableName: "Brand")
                        .font(.system(size: 26, weight: .heavy))
                        .foregroundColor(ivory)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    // The name is at the top of the settings (Brand/BrandSettings.swift), the wipe at the bottom.
                    Button(action: onOpenSettings) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(ivory)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(Text("brand.home.settings", tableName: "Brand"))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .padding(.bottom, 14)
            .background(forest)

            Image(colorScheme == .dark ? "passmot_bandeau_bord_dark" : "passmot_bandeau_bord")
                .resizable(resizingMode: .tile)
                .frame(height: 20)
                .accessibilityHidden(true)
        }
    }

    /// One conversation on plain paper; a thin line separates it from the next.
    private func conversationRow(_ row: Row, showDivider: Bool) -> some View {
        let key = peerListModel.brandIdentityKey(for: row.peerID)
        return BrandSwipeRow(
            rowID: row.id,
            openRowID: $openSwipeRowID,
            leading: [
                BrandPaperAction(
                    id: "read",
                    title: String(localized: row.unread ? "brand.swipe.read" : "brand.swipe.unread", table: "Brand"),
                    systemImage: row.unread ? "envelope.open" : "envelope.badge",
                    note: "passmot_billet_abricot_2",
                    ink: ink,
                    action: { peerListModel.brandSetUnread(!row.unread, for: row.peerID) }
                ),
            ],
            trailing: [
                BrandPaperAction(
                    id: "pin",
                    title: String(localized: row.isPinned ? "brand.swipe.unpin" : "brand.swipe.pin", table: "Brand"),
                    systemImage: row.isPinned ? "pin.slash" : "pin",
                    note: "passmot_billet_foret_2",
                    ink: ivory,
                    action: { pinned.toggle(key) }
                ),
                BrandPaperAction(
                    id: "delete",
                    title: String(localized: "brand.swipe.delete", table: "Brand"),
                    systemImage: "trash",
                    note: "passmot_billet_brique_2",
                    ink: .white,
                    action: { pendingDelete = row.peerID }
                ),
            ],
            background: colorScheme == .dark ? Color(red: 16/255, green: 44/255, blue: 35/255) : ivory,
            onTap: { onOpenChat(row.peerID) }
        ) {
            HStack(spacing: 14) {
                BrandNoteView(name: row.name, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(verbatim: row.name)
                            .font(.system(size: 16, weight: row.unread ? .heavy : .semibold))
                            .foregroundColor(colorScheme == .dark ? ivory : ink)
                            .lineLimit(1)
                        if row.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 11))
                                .foregroundColor(Color(red: 156/255, green: 79/255, blue: 29/255))
                        }
                    }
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
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(minHeight: 72)
            .contentShape(Rectangle())
            .brandChatActions(peerID: row.peerID, hasUnread: row.unread)
        }
        .overlay(alignment: .bottom) {
            if showDivider {
                // Starts under the name, past the note, as in the approved mockup A.
                forest.opacity(0.12)
                    .frame(height: 1)
                    .padding(.leading, 82)
                    .padding(.trailing, 20)
            }
        }
    }

    // MARK: - Rooms

    /// A public room listed like a conversation: Bluetooth around me, then the Internet
    /// rooms by area and the saved places (Brand mockup "Salons sous les conversations").
    private struct RoomRow: Identifiable {
        enum Kind {
            case mesh, nearby(GeohashChannelLevel), bookmark
            var isMesh: Bool {
                if case .mesh = self { return true }
                return false
            }
        }
        let id: String
        let kind: Kind
        let channel: ChannelID
        let title: String
        let count: Int
        let open: () -> Void
    }

    private var roomRows: [RoomRow] {
        var rows = [
            RoomRow(id: "mesh", kind: .mesh, channel: .mesh, title: String(localized: "brand.room.title", table: "Brand"),
                    count: peerListModel.reachableMeshPeerCount, open: { locationChannelsModel.select(.mesh) }),
        ]
        var listed = Set<String>()
        // Neighborhood and city only: street, region and country stay behind "another place".
        for channel in locationChannelsModel.availableChannels where channel.level == .neighborhood || channel.level == .city {
            listed.insert(channel.geohash)
            rows.append(RoomRow(id: "nearby-\(channel.geohash)", kind: .nearby(channel.level), channel: .location(channel),
                                title: Self.levelTitle(channel.level), count: peerListModel.participantCount(for: channel.geohash),
                                open: { locationChannelsModel.select(.location(channel)) }))
        }
        for geohash in locationChannelsModel.bookmarks where !listed.contains(geohash) {
            let level = GeohashChannelLevel.allCases.first { $0.precision == geohash.count } ?? .city
            let title = locationChannelsModel.bookmarkNames[geohash] ?? "#\(geohash)"
            rows.append(RoomRow(id: "bookmark-\(geohash)", kind: .bookmark, channel: .location(GeohashChannel(level: level, geohash: geohash)),
                                title: title, count: peerListModel.participantCount(for: geohash),
                                open: { locationChannelsModel.openLocationChannel(for: geohash) }))
        }
        return rows
    }

    private static func levelTitle(_ level: GeohashChannelLevel) -> String {
        switch level {
        case .building, .block: return String(localized: "brand.rooms.level.block", table: "Brand")
        case .neighborhood: return String(localized: "brand.rooms.level.neighborhood", table: "Brand")
        case .city: return String(localized: "brand.rooms.level.city", table: "Brand")
        case .province: return String(localized: "brand.rooms.level.province", table: "Brand")
        case .region: return String(localized: "brand.rooms.level.region", table: "Brand")
        }
    }

    private var rooms: some View {
        let rows = roomRows
        return VStack(alignment: .leading, spacing: 0) {
            Text("brand.rooms.section", tableName: "Brand")
                .font(.title2.weight(.heavy))
                .foregroundColor(colorScheme == .dark ? ivory : forest)
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 8)
                .accessibilityAddTraits(.isHeader)
            ForEach(rows) { room in
                roomRow(room)
                divider
            }
            if locationChannelsModel.availableChannels.isEmpty {
                // Internet rooms need the approximate position once.
                Button {
                    locationChannelsModel.enableAndRefresh()
                } label: {
                    HStack(spacing: 12) {
                        roomIcon(systemName: "location", background: apricot, tint: ink)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("brand.rooms.enable_location", tableName: "Brand")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(colorScheme == .dark ? ivory : ink)
                            Text("brand.rooms.enable_location_hint", tableName: "Brand")
                                .font(.system(size: 14))
                                .foregroundColor(Color(red: 83/255, green: 99/255, blue: 87/255))
                        }
                        Spacer(minLength: 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .frame(minHeight: 72)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                divider
            }
            Button {
                // The upstream sheet keeps the region, the map and the custom places.
                onOpenRoom()
                appChromeModel.isLocationChannelsSheetPresented = true
            } label: {
                Text("brand.rooms.other_place", tableName: "Brand")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(red: 156/255, green: 79/255, blue: 29/255))
                    .padding(.horizontal, 20)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
        }
    }

    private var divider: some View {
        forest.opacity(0.12)
            .frame(height: 1)
            .padding(.leading, 82)
            .padding(.trailing, 20)
    }

    private func roomRow(_ room: RoomRow) -> some View {
        let last = peerListModel.brandPublicMessages(for: room.channel).last { $0.sender != "system" }
        let preview = last.map { String.localizedStringWithFormat(String(localized: "brand.rooms.preview", table: "Brand"), $0.sender, self.preview(of: $0)) }
            ?? String(localized: "brand.rooms.no_message", table: "Brand")
        let network: String
        switch room.kind {
        case .mesh: network = String.localizedStringWithFormat(String(localized: "brand.rooms.bluetooth", table: "Brand"), room.count)
        default: network = String.localizedStringWithFormat(String(localized: "brand.rooms.internet", table: "Brand"), room.count)
        }
        return Button {
            room.open()
            onOpenRoom()
        } label: {
            HStack(spacing: 12) {
                switch room.kind {
                case .mesh: roomIcon(systemName: "dot.radiowaves.left.and.right", background: forest, tint: apricot)
                case .nearby(let level): roomIcon(systemName: Self.levelSymbol(level), background: apricot, tint: ink)
                case .bookmark: roomIcon(systemName: "star.fill", background: Color(red: 237/255, green: 232/255, blue: 220/255), tint: Color(red: 156/255, green: 79/255, blue: 29/255))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: room.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(colorScheme == .dark ? ivory : ink)
                        .lineLimit(1)
                    Text(verbatim: preview)
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 83/255, green: 99/255, blue: 87/255))
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 4) {
                    if let last {
                        Text(last.timestamp, style: Calendar.current.isDateInToday(last.timestamp) ? .time : .date)
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 111/255, green: 125/255, blue: 111/255))
                    }
                    Text(verbatim: network)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(room.kind.isMesh ? forest : Color(red: 156/255, green: 79/255, blue: 29/255))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(minHeight: 72)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func roomIcon(systemName: String, background: Color, tint: Color) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(tint)
            .frame(width: 44, height: 44)
            .background(Circle().fill(background))
    }

    private static func levelSymbol(_ level: GeohashChannelLevel) -> String {
        switch level {
        case .building, .block: return "mappin.and.ellipse"
        case .neighborhood: return "house"
        case .city: return "building.2"
        case .province: return "map"
        case .region: return "globe.europe.africa"
        }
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
