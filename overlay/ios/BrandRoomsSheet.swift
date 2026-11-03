import SwiftUI
#if os(iOS)
import UIKit
#endif

/// Passmot's room selector, in place of bitchat's location sheet: around me over Bluetooth,
/// the areas near me over the Internet with a favorite star each, then the favorites.
/// Everything goes through `LocationChannelsModel`; bitchat's own sheet stays one tap away
/// for the map, the street level and a precise place.
struct BrandRoomsSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var locationChannelsModel: LocationChannelsModel
    @EnvironmentObject private var peerListModel: PeerListModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var showMoreOptions = false

    private let forest = Color(red: 23/255, green: 75/255, blue: 60/255)
    private let apricot = Color(red: 243/255, green: 164/255, blue: 107/255)
    private let ivory = Color(red: 246/255, green: 243/255, blue: 236/255)
    private let ink = Color(red: 16/255, green: 44/255, blue: 35/255)
    private let rust = Color(red: 156/255, green: 79/255, blue: 29/255)
    private let muted = Color(red: 83/255, green: 99/255, blue: 87/255)
    private let selectedFill = Color(red: 238/255, green: 243/255, blue: 239/255)

    private static let levels: [GeohashChannelLevel] = [.neighborhood, .city, .province, .region]

    private var nearby: [GeohashChannel] {
        Self.levels.compactMap { level in locationChannelsModel.availableChannels.first { $0.level == level } }
    }

    private var favorites: [String] {
        let listed = Set(nearby.map(\.geohash))
        return locationChannelsModel.bookmarks.filter { !listed.contains($0) }
    }

    private var isMeshSelected: Bool {
        if case .mesh = locationChannelsModel.selectedChannel { return true }
        return false
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                Text("brand.rooms.section", tableName: "Brand")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(textColor)
                    .padding(.bottom, 10)
                    .accessibilityAddTraits(.isHeader)

                meshRow

                sectionLabel("brand.rooms.sheet.nearby")
                if nearby.isEmpty {
                    enableInternetRooms
                } else {
                    ForEach(nearby, id: \.geohash) { channel in
                        areaRow(channel)
                    }
                }

                if !favorites.isEmpty {
                    sectionLabel("brand.rooms.sheet.favorites")
                    ForEach(favorites, id: \.self) { geohash in
                        favoriteRow(geohash)
                    }
                }

                Button { showMoreOptions = true } label: {
                    Text("brand.rooms.sheet.more", tableName: "Brand")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(rust)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .padding(.top, 10)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 32)
        }
        .background((colorScheme == .dark ? ink : ivory).ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .onAppear {
            if locationChannelsModel.permissionState == .authorized {
                locationChannelsModel.refreshChannels()
            }
            locationChannelsModel.beginLiveRefresh()
        }
        .onDisappear { locationChannelsModel.endLiveRefresh() }
        .onChange(of: locationChannelsModel.permissionState) { newValue in
            if newValue == .authorized { locationChannelsModel.refreshChannels() }
        }
        .sheet(isPresented: $showMoreOptions) {
            LocationChannelsSheet(isPresented: $showMoreOptions)
                .environmentObject(locationChannelsModel)
                .environmentObject(peerListModel)
        }
    }

    private var textColor: Color { colorScheme == .dark ? ivory : ink }

    // MARK: - Rows

    private var meshRow: some View {
        let count = peerListModel.reachableMeshPeerCount
        return Button {
            locationChannelsModel.select(.mesh)
            isPresented = false
        } label: {
            HStack(spacing: 12) {
                icon("dot.radiowaves.left.and.right", background: forest, tint: apricot)
                VStack(alignment: .leading, spacing: 2) {
                    Text("brand.room.title", tableName: "Brand")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textColor)
                    Text(String.localizedStringWithFormat(String(localized: "brand.rooms.sheet.mesh_subtitle", table: "Brand"), count))
                        .font(.system(size: 13))
                        .foregroundColor(muted)
                }
                Spacer(minLength: 4)
                if isMeshSelected { checkmark }
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 12).fill(isMeshSelected ? selectedFill : .clear))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, -10)
    }

    private func areaRow(_ channel: GeohashChannel) -> some View {
        let title: String = {
            let level = String(localized: String.LocalizationValue(Self.levelKey(channel.level)), table: "Brand")
            guard let name = locationChannelsModel.locationName(for: channel.level) else { return level }
            return String.localizedStringWithFormat(String(localized: "brand.rooms.sheet.area_title", table: "Brand"), level, name)
        }()
        return roomRow(
            title: title,
            coverage: Self.coverage(forPrecision: channel.geohash.count),
            count: peerListModel.participantCount(for: channel.geohash),
            isSelected: locationChannelsModel.isSelected(channel),
            geohash: channel.geohash,
            open: { locationChannelsModel.select(.location(channel)) }
        )
    }

    private func favoriteRow(_ geohash: String) -> some View {
        roomRow(
            title: locationChannelsModel.bookmarkNames[geohash] ?? "#\(geohash)",
            coverage: Self.coverage(forPrecision: geohash.count),
            count: peerListModel.participantCount(for: geohash),
            isSelected: {
                if case .location(let channel) = locationChannelsModel.selectedChannel { return channel.geohash == geohash }
                return false
            }(),
            geohash: geohash,
            open: { locationChannelsModel.openLocationChannel(for: geohash) }
        )
        .onAppear { locationChannelsModel.resolveBookmarkNameIfNeeded(for: geohash) }
    }

    private func roomRow(title: String, coverage: String, count: Int, isSelected: Bool, geohash: String, open: @escaping () -> Void) -> some View {
        let isFavorite = locationChannelsModel.isBookmarked(geohash)
        return HStack(spacing: 12) {
            Button {
                open()
                isPresented = false
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: title)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(textColor)
                            .lineLimit(1)
                        Text(String.localizedStringWithFormat(String(localized: "brand.rooms.sheet.people", table: "Brand"), coverage, count))
                            .font(.system(size: 13))
                            .foregroundColor(muted)
                    }
                    Spacer(minLength: 4)
                    if isSelected { checkmark }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { locationChannelsModel.toggleBookmark(geohash) } label: {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .font(.system(size: 18))
                    .foregroundColor(isFavorite ? rust : Color(red: 184/255, green: 180/255, blue: 159/255))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(isFavorite ? "brand.rooms.sheet.unfavorite" : "brand.rooms.sheet.favorite", tableName: "Brand"))
        }
        .frame(minHeight: 56)
    }

    /// Internet rooms need the approximate position once; a refusal is fixed in Settings.
    @ViewBuilder
    private var enableInternetRooms: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("brand.rooms.sheet.location_explainer", tableName: "Brand")
                .font(.system(size: 14))
                .foregroundColor(muted)
                .fixedSize(horizontal: false, vertical: true)
            switch locationChannelsModel.permissionState {
            case .denied, .restricted:
                Button {
                    #if os(iOS)
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    #endif
                } label: {
                    actionLabel("brand.rooms.sheet.open_settings")
                }
                .buttonStyle(.plain)
            case .authorized:
                ProgressView()
            default:
                Button { locationChannelsModel.enableAndRefresh() } label: {
                    actionLabel("brand.rooms.sheet.enable")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - Pieces

    private func sectionLabel(_ key: LocalizedStringKey) -> some View {
        Text(key, tableName: "Brand")
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(muted)
            .textCase(.uppercase)
            .padding(.top, 18)
            .padding(.bottom, 2)
            .accessibilityAddTraits(.isHeader)
    }

    private func actionLabel(_ key: LocalizedStringKey) -> some View {
        Text(key, tableName: "Brand")
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(ink)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(RoundedRectangle(cornerRadius: 12).fill(apricot))
    }

    private func icon(_ systemName: String, background: Color, tint: Color) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(tint)
            .frame(width: 40, height: 40)
            .background(Circle().fill(background))
    }

    private var checkmark: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(forest)
    }

    /// Approximate width of a geohash cell, the same table bitchat shows in its own sheet.
    static func coverage(forPrecision length: Int) -> String {
        let meters: Double
        switch length {
        case 2: meters = 1_250_000
        case 3: meters = 156_000
        case 4: meters = 39_100
        case 5: meters = 4_890
        case 6: meters = 1_220
        case 7: meters = 153
        case 8: meters = 38.2
        case 9: meters = 4.77
        case 10: meters = 1.19
        default: meters = length <= 1 ? 5_000_000 : 1.19 * pow(0.25, Double(length - 10))
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let km = meters / 1000
        if km >= 1 {
            formatter.maximumFractionDigits = km >= 100 ? 0 : 1
            return "~\(formatter.string(from: NSNumber(value: km)) ?? "\(km)") km"
        }
        formatter.maximumFractionDigits = 0
        return "~\(formatter.string(from: NSNumber(value: meters)) ?? "\(meters)") m"
    }

    private static func levelKey(_ level: GeohashChannelLevel) -> String {
        switch level {
        case .building, .block: return "brand.rooms.level.block"
        case .neighborhood: return "brand.rooms.level.neighborhood"
        case .city: return "brand.rooms.level.city"
        case .province: return "brand.rooms.level.province"
        case .region: return "brand.rooms.level.region"
        }
    }
}
