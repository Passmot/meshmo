import CoreBluetooth
import SwiftUI

/// Uses the existing app model. No extra central manager, scanner, or radio session.
struct BrandDiagnosticsCard: View {
    @EnvironmentObject private var chrome: AppChromeModel
    @EnvironmentObject private var peers: PeerListModel
    @State private var expanded = false

    private var state: BrandRadioState {
        let enabled: Bool? = chrome.bluetoothState == .poweredOn ? true
            : chrome.bluetoothState == .poweredOff ? false : nil
        return .resolve(
            available: chrome.bluetoothState != .unsupported,
            authorized: chrome.bluetoothState != .unauthorized,
            enabled: enabled,
            peers: peers.reachableMeshPeerCount
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DisclosureGroup(isExpanded: $expanded) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(LocalizedStringKey(state.helpKey), tableName: "Brand")
                        .font(.body)
                    Text("brand.diagnostic.scope", tableName: "Brand")
                        .font(.footnote)
                    Text("brand.diagnostic.background", tableName: "Brand")
                        .font(.footnote)
                    Text("brand.bitchat_notice.body", tableName: "Brand")
                    Text("brand.bitchat_notice.fix_ios", tableName: "Brand")
                    #if os(iOS)
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Text("brand.diagnostic.settings", tableName: "Brand")
                            .frame(minHeight: 44)
                    }
                    #endif
                }
                .foregroundColor(BrandColor.text)
                .padding(.top, 8)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text("brand.diagnostic.title", tableName: "Brand")
                        .font(.headline)
                    Text(LocalizedStringKey(state.titleKey), tableName: "Brand")
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundColor(BrandColor.text)
                .padding(.vertical, 6)
            }
            .tint(BrandColor.accent)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(BrandColor.card))
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}
