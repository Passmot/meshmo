import SwiftUI
#if os(iOS)
import UIKit
#endif

/// bitchat and Passmot advertise the same Bluetooth service, so on one phone a private message
/// for Passmot can land in bitchat. Nothing in the network can tell them apart; this card only
/// tells the person, while bitchat is installed.
@MainActor
final class BrandBitchatNotice: ObservableObject {
    static let shared = BrandBitchatNotice()
    @Published private(set) var isVisible = false

    private let snoozeKey = "passmot.bitchatNotice.snoozedUntil"
    private static let snooze: TimeInterval = 7 * 24 * 3600

    /// Checked at launch and each time the app comes back, so removing bitchat hides the card.
    func refresh() {
        let snoozedUntil = UserDefaults.standard.double(forKey: snoozeKey)
        isVisible = Self.isBitchatInstalled && Date().timeIntervalSince1970 >= snoozedUntil
    }

    func dismiss() {
        UserDefaults.standard.set(Date().timeIntervalSince1970 + Self.snooze, forKey: snoozeKey)
        isVisible = false
    }

    /// bitchat registers the `bitchat` URL scheme; Passmot declares it in LSApplicationQueriesSchemes.
    private static var isBitchatInstalled: Bool {
        #if os(iOS)
        guard let url = URL(string: "bitchat://") else { return false }
        return UIApplication.shared.canOpenURL(url)
        #else
        return false
        #endif
    }
}

struct BrandBitchatNoticeCard: View {
    @ObservedObject private var notice = BrandBitchatNotice.shared
    @Environment(\.scenePhase) private var scenePhase

    private let forest = Color(red: 23/255, green: 75/255, blue: 60/255)
    private let ink = Color(red: 16/255, green: 44/255, blue: 35/255)
    private let rust = Color(red: 156/255, green: 79/255, blue: 29/255)
    private let muted = Color(red: 83/255, green: 99/255, blue: 87/255)
    private let ivory = Color(red: 246/255, green: 243/255, blue: 236/255)

    var body: some View {
        Group {
            if notice.isVisible {
                VStack(alignment: .leading, spacing: 8) {
                    Text("brand.bitchat_notice.title", tableName: "Brand")
                        .font(.brand(size: 16, weight: .heavy))
                        .foregroundColor(rust)
                        .accessibilityAddTraits(.isHeader)
                    Text("brand.bitchat_notice.body", tableName: "Brand")
                        .font(.brand(size: 15))
                        .foregroundColor(ink)
                    Text("brand.bitchat_notice.fix_ios", tableName: "Brand")
                        .font(.brand(size: 15))
                        .foregroundColor(muted)
                    Button { notice.dismiss() } label: {
                        Text("brand.bitchat_notice.ok", tableName: "Brand")
                            .font(.brand(size: 15, weight: .bold))
                            .foregroundColor(ivory)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(Capsule().fill(forest))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(rust.opacity(0.35), lineWidth: 1))
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 4)
            }
        }
        .onAppear { notice.refresh() }
        .onChange(of: scenePhase) { phase in
            if phase == .active { notice.refresh() }
        }
    }
}
