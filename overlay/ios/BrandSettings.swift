import SwiftUI

/// The user's name at the top of the settings pane; it used to live in the home menu.
struct BrandNameSetting: View {
    @EnvironmentObject private var appChromeModel: AppChromeModel
    @State private var editing = false
    @State private var draft = ""

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("brand.name.label", tableName: "Brand")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                Text(verbatim: appChromeModel.nickname)
                    .font(.system(size: 17, weight: .bold))
            }
            Spacer()
            Button {
                draft = appChromeModel.nickname
                editing = true
            } label: {
                Text("brand.settings.change", tableName: "Brand")
                    .font(.system(size: 15, weight: .semibold))
            }
        }
        .alert(Text("brand.name.title", tableName: "Brand"), isPresented: $editing) {
            TextField(String(localized: "brand.name.label", table: "Brand"), text: $draft)
            Button(String(localized: "brand.menu.save", table: "Brand")) {
                let name = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty else { return }
                appChromeModel.setNickname(String(name.prefix(24)))
                appChromeModel.validateAndSaveNickname()
            }
            Button(String(localized: "brand.menu.cancel", table: "Brand"), role: .cancel) {}
        }
    }
}
