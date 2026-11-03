import BitFoundation
import SwiftUI

private let brandForest = Color(red: 23/255, green: 75/255, blue: 60/255)
private let brandApricot = Color(red: 243/255, green: 164/255, blue: 107/255)
private let brandInk = Color(red: 16/255, green: 44/255, blue: 35/255)

/// Leading part of the public room header: back to home, room name, who is in range.
struct BrandRoomTitle: View {
    let geohash: String?
    let inRange: Int
    let onBack: () -> Void
    /// Opens bitchat's room selector (mesh, areas, saved places), as the bitchat/ logo row does.
    var onSelectRoom: (() -> Void)? = nil
    @ThemedPalette private var palette

    private var subtitle: String {
        if geohash != nil { return String(localized: "brand.room.area_subtitle", table: "Brand") }
        switch inRange {
        case 0: return String(localized: "brand.room.subtitle_none", table: "Brand")
        case 1: return String(localized: "brand.room.subtitle_one", table: "Brand")
        default: return String.localizedStringWithFormat(String(localized: "brand.room.subtitle_other", table: "Brand"), inRange)
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(palette.accent)
                    .frame(width: 32, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("brand.header.back_home", tableName: "Brand"))

            ZStack {
                Circle().fill(brandApricot)
                Image(systemName: "person.2.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(brandInk)
            }
            .frame(width: 36, height: 36)
            .accessibilityHidden(true)

            Button(action: { onSelectRoom?() }) {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 4) {
                        Text(geohash.map { "#\($0)" } ?? String(localized: "brand.room.title", table: "Brand"))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(palette.primary)
                            .lineLimit(1)
                            .accessibilityAddTraits(.isHeader)
                        if onSelectRoom != nil {
                            Image(systemName: "chevron.down")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(palette.accent)
                        }
                    }
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(palette.secondary)
                        .lineLimit(1)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(onSelectRoom == nil)
            .accessibilityHint(Text("brand.room.select", tableName: "Brand"))
            .layoutPriority(1)
        }
    }
}

/// Center of the private conversation header: the person's note, name and connection state.
/// Tapping it opens the fingerprint screen, as the upstream info button did.
struct BrandConversationTitle: View {
    let headerState: PrivateConversationHeaderState
    let onTap: () -> Void
    @ThemedPalette private var palette

    private var status: String {
        if headerState.isGroupConversation { return String(localized: "brand.dm.status_group", table: "Brand") }
        let secured: Bool = {
            switch headerState.encryptionStatus {
            case .noiseSecured, .noiseVerified: return true
            default: return false
            }
        }()
        switch headerState.availability {
        case .nostrAvailable: return String(localized: "brand.dm.status_internet", table: "Brand")
        case .bluetoothConnected, .meshReachable:
            return secured
                ? String(localized: "brand.dm.status_encrypted_in_range", table: "Brand")
                : String(localized: "brand.dm.status_in_range", table: "Brand")
        case .offline:
            return secured
                ? String(localized: "brand.dm.status_encrypted", table: "Brand")
                : String(localized: "brand.dm.status_out_of_range", table: "Brand")
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                BrandNoteView(name: headerState.displayName, size: 38)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: headerState.displayName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(palette.primary)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10))
                            .foregroundColor(Color(red: 156/255, green: 79/255, blue: 29/255))
                        Text(status)
                            .font(.system(size: 12))
                            .foregroundColor(palette.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Initial on a small torn paper note, as on the home screen.
struct BrandNoteView: View {
    let name: String
    let size: CGFloat

    /// The random "anonNNNN" names bitchat assigns, and names not announced yet.
    static func isDefaultName(_ name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty || trimmed == "?"
            || trimmed.range(of: "^anon[0-9]{3,}(#\\w+)?$", options: [.regularExpression, .caseInsensitive]) != nil
    }
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let variant = abs(name.hashValue)
        let color = variant % 3
        let cut = variant % 3 + 1
        let image: String = {
            switch color {
            case 0: return colorScheme == .dark ? "passmot_billet_foret_\(cut)_dark" : "passmot_billet_foret_\(cut)"
            case 1: return "passmot_billet_abricot_\(cut)"
            default: return "passmot_billet_ivoire_\(cut)"
            }
        }()
        return ZStack {
            Image(image)
                .resizable()
                .scaledToFit()
                .rotationEffect(.degrees(variant % 2 == 0 ? -4 : 3))
            if Self.isDefaultName(name) {
                // Default "anonNNNN" names carry no initial worth showing: a plain silhouette instead.
                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundColor((color == 0 ? Color(red: 246/255, green: 243/255, blue: 236/255) : brandInk).opacity(0.8))
            } else {
                Text(verbatim: name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "?")
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundColor(color == 0 ? Color(red: 246/255, green: 243/255, blue: 236/255) : brandInk)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
