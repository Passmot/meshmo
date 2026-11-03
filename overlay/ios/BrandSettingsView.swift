import SwiftUI

/// Passmot's settings, replacing bitchat's Settings/Info sheet. The preferences are bitchat's
/// own (same stores, same calls as `AppInfoView`); only their presentation changes.
struct BrandSettingsView: View {
    var topologyProvider: (@MainActor () -> MeshTopologyDisplayModel)?
    var onPanicWipe: (@MainActor () -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var locationChannelsModel: LocationChannelsModel
    @ObservedObject private var bridgeService = BridgeService.shared
    @State private var liveVoiceEnabled = PTTSettings.liveVoiceEnabled
    @State private var hideMessagePreviews = NotificationPrivacySettings.hideMessagePreviews
    @AppStorage(AppLanguageSettings.overrideKey) private var languageOverride = ""
    @State private var showLanguageRestartNote = false
    @State private var showPanicConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BrandSettingsSection("brand.settings.me") {
                        BrandNameSetting()
                            .tint(BrandSettingsStyle.rust)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                    }

                    BrandSettingsSection("brand.settings.language.section") {
                        languageRow
                    }

                    BrandSettingsSection("brand.settings.messages") {
                        BrandSettingsToggle(
                            title: "brand.settings.live_voice",
                            hint: "brand.settings.live_voice.hint",
                            isOn: Binding(
                                get: { liveVoiceEnabled },
                                set: { liveVoiceEnabled = $0; PTTSettings.liveVoiceEnabled = $0 }
                            )
                        )
                        BrandSettingsDivider()
                        BrandSettingsToggle(
                            title: "brand.settings.hide_previews",
                            hint: "brand.settings.hide_previews.hint",
                            isOn: Binding(
                                get: { hideMessagePreviews },
                                set: { hideMessagePreviews = $0; NotificationPrivacySettings.hideMessagePreviews = $0 }
                            )
                        )
                    }

                    BrandSettingsSection("brand.settings.network") {
                        BrandSettingsToggle(
                            title: "brand.settings.tor",
                            hint: "brand.settings.tor.hint",
                            isOn: Binding(
                                get: { locationChannelsModel.userTorEnabled },
                                set: { locationChannelsModel.setUserTorEnabled($0) }
                            )
                        ) {
                            if !locationChannelsModel.userTorEnabled {
                                BrandSettingsNote("brand.settings.tor.off", color: BrandSettingsStyle.danger)
                            }
                        }
                        BrandSettingsDivider()
                        BrandSettingsToggle(
                            title: "brand.settings.bridge",
                            hint: "brand.settings.bridge.hint",
                            isOn: Binding(
                                get: { bridgeService.isEnabled },
                                set: { bridgeService.setEnabled($0) }
                            )
                        ) {
                            if bridgeService.isEnabled {
                                if let cell = bridgeService.activeCell {
                                    BrandSettingsNote(verbatim: String.localizedStringWithFormat(String(localized: "brand.settings.bridge.cell", table: "Brand"), cell))
                                } else {
                                    BrandSettingsNote("brand.settings.bridge.no_cell")
                                }
                            }
                        }
                        BrandSettingsDivider()
                        NavigationLink {
                            BrandAdvancedSettingsView(topologyProvider: topologyProvider)
                                .environmentObject(locationChannelsModel)
                        } label: {
                            BrandSettingsLink(title: "brand.settings.advanced", hint: "brand.settings.advanced.hint")
                        }
                        .buttonStyle(.plain)
                    }

                    if let onPanicWipe {
                        wipe(onPanicWipe)
                    }

                    Text(verbatim: versionLine)
                        .font(.system(size: 12))
                        .foregroundColor(BrandSettingsStyle.faint)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                BrandSettingsBand(title: "brand.settings.title", onClose: { dismiss() })
            }
            .background(BrandSettingsStyle.page(colorScheme).ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(BrandSettingsStyle.forest)
    }

    // MARK: - Rows

    private var languageRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Menu {
                Button { selectLanguage(nil) } label: {
                    checked(String(localized: "brand.settings.language.system", table: "Brand"), languageOverride.isEmpty)
                }
                Divider()
                ForEach(AppLanguageSettings.availableLanguages, id: \.self) { code in
                    Button { selectLanguage(code) } label: {
                        checked(AppLanguageSettings.endonym(for: code), languageOverride == code)
                    }
                }
            } label: {
                HStack {
                    Text("brand.settings.language", tableName: "Brand")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(BrandSettingsStyle.text(colorScheme))
                    Spacer()
                    Group {
                        if languageOverride.isEmpty {
                            Text("brand.settings.language.system", tableName: "Brand")
                        } else {
                            Text(verbatim: AppLanguageSettings.endonym(for: languageOverride))
                        }
                    }
                    .font(.system(size: 15))
                    .foregroundColor(BrandSettingsStyle.muted)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(BrandSettingsStyle.muted)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showLanguageRestartNote {
                BrandSettingsNote("brand.settings.language.restart")
            }
        }
        .padding(14)
    }

    private func checked(_ title: String, _ isSelected: Bool) -> some View {
        HStack {
            Text(verbatim: title)
            if isSelected { Image(systemName: "checkmark") }
        }
    }

    private func selectLanguage(_ code: String?) {
        let previous = languageOverride
        AppLanguageSettings.setOverride(code)
        languageOverride = code ?? ""
        if languageOverride != previous { showLanguageRestartNote = true }
    }

    private func wipe(_ action: @escaping @MainActor () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { showPanicConfirmation = true } label: {
                Text("brand.menu.wipe", tableName: "Brand")
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundColor(BrandSettingsStyle.danger)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(BrandSettingsStyle.danger, lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            .confirmationDialog(
                Text("brand.settings.wipe.confirm", tableName: "Brand"),
                isPresented: $showPanicConfirmation,
                titleVisibility: .visible
            ) {
                Button(String(localized: "brand.settings.wipe.action", table: "Brand"), role: .destructive) { action() }
                Button(String(localized: "brand.menu.cancel", table: "Brand"), role: .cancel) {}
            }
            BrandSettingsNote("brand.settings.wipe.note")
                .padding(.horizontal, 4)
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
    }

    private var versionLine: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        return String.localizedStringWithFormat(String(localized: "brand.settings.version", table: "Brand"), version)
    }
}

/// The technical settings bitchat shows up front: relays, location notes, location access, the mesh map.
struct BrandAdvancedSettingsView: View {
    var topologyProvider: (@MainActor () -> MeshTopologyDisplayModel)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var locationChannelsModel: LocationChannelsModel
    @State private var locationNotesEnabled = LocationNotesSettings.enabled
    @State private var customRelays = NostrRelaySettings.customRelays()
    @State private var relayInput = ""
    @State private var relayError: String?
    @State private var showTopology = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BrandSettingsSection("brand.settings.relays") {
                    relays
                }

                BrandSettingsSection("brand.settings.location") {
                    BrandSettingsToggle(
                        title: "brand.settings.notes",
                        hint: "brand.settings.notes.hint",
                        isOn: Binding(
                            get: { locationNotesEnabled },
                            set: { newValue in
                                locationNotesEnabled = newValue
                                LocationNotesSettings.enabled = newValue
                                if newValue { LocationChannelManager.shared.enableLocationChannels() }
                            }
                        )
                    )
                    BrandSettingsDivider()
                    locationAccess
                }

                if topologyProvider != nil {
                    BrandSettingsSection("brand.settings.diagnostics") {
                        Button { showTopology = true } label: {
                            BrandSettingsLink(title: "brand.settings.map", hint: "brand.settings.map.hint")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            BrandSettingsBand(title: "brand.settings.advanced", onBack: { dismiss() })
        }
        .background(BrandSettingsStyle.page(colorScheme).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showTopology) {
            if let topologyProvider {
                MeshTopologyView(provider: topologyProvider)
            }
        }
        // A panic wipe clears the relay list from outside this view.
        .onReceive(NotificationCenter.default.publisher(for: NostrRelaySettings.didChangeNotification)) { _ in
            customRelays = NostrRelaySettings.customRelays()
        }
    }

    private var relays: some View {
        VStack(alignment: .leading, spacing: 10) {
            BrandSettingsNote("brand.settings.relays.hint")
            ForEach(NostrRelayManager.builtInRelayURLs.sorted(), id: \.self) { relay in
                HStack(spacing: 6) {
                    relayText(relay, color: BrandSettingsStyle.muted)
                    Spacer(minLength: 4)
                    Text("brand.settings.relays.built_in", tableName: "Brand")
                        .font(.system(size: 12))
                        .foregroundColor(BrandSettingsStyle.faint)
                }
            }
            ForEach(customRelays, id: \.self) { relay in
                HStack(spacing: 6) {
                    relayText(relay, color: BrandSettingsStyle.text(colorScheme))
                    Spacer(minLength: 4)
                    Button {
                        NostrRelaySettings.remove(relay)
                        customRelays = NostrRelaySettings.customRelays()
                    } label: {
                        Image(systemName: "minus.circle.fill").foregroundColor(BrandSettingsStyle.danger)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("brand.settings.relays.remove", tableName: "Brand"))
                }
            }
            if customRelays.count < NostrRelaySettings.maxCustomRelays {
                HStack(spacing: 8) {
                    TextField("wss://relay.example.com", text: $relayInput)
                        .font(.system(size: 15))
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .onSubmit(addRelay)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(BrandSettingsStyle.field(colorScheme)))
                    Button(action: addRelay) {
                        Text("brand.settings.relays.add", tableName: "Brand")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(BrandSettingsStyle.rust)
                    }
                    .buttonStyle(.plain)
                    .disabled(relayInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            if let relayError {
                BrandSettingsNote(verbatim: relayError, color: BrandSettingsStyle.danger)
            }
        }
        .padding(14)
    }

    private func relayText(_ relay: String, color: Color) -> some View {
        Text(verbatim: relay)
            .font(.system(size: 14))
            .foregroundColor(color)
            .lineLimit(1)
            .truncationMode(.middle)
    }

    private func addRelay() {
        switch NostrRelaySettings.add(relayInput, builtIn: NostrRelayManager.builtInRelayURLs) {
        case .success:
            relayInput = ""
            relayError = nil
            customRelays = NostrRelaySettings.customRelays()
        case .failure(let failure):
            switch failure {
            case .malformed: relayError = String(localized: "brand.settings.relays.error.malformed", table: "Brand")
            case .alreadyPresent: relayError = String(localized: "brand.settings.relays.error.duplicate", table: "Brand")
            case .limitReached: relayError = String.localizedStringWithFormat(String(localized: "brand.settings.relays.error.limit", table: "Brand"), NostrRelaySettings.maxCustomRelays)
            }
        }
    }

    /// The app may only prompt while never asked; afterwards the switch lives in the system settings.
    @ViewBuilder
    private var locationAccess: some View {
        switch locationChannelsModel.permissionState {
        case .authorized:
            Button(action: SystemSettings.location.open) {
                BrandSettingsLink(title: "brand.settings.location.on", hint: "brand.settings.location.on.hint")
            }
            .buttonStyle(.plain)
        case .notDetermined:
            Button { locationChannelsModel.enableLocationChannels() } label: {
                BrandSettingsLink(title: "brand.settings.location.ask", hint: "brand.settings.location.ask.hint")
            }
            .buttonStyle(.plain)
        case .denied, .restricted:
            Button(action: SystemSettings.location.open) {
                BrandSettingsLink(title: "brand.settings.location.off", hint: "brand.settings.location.off.hint")
            }
            .buttonStyle(.plain)
        }
    }
}

/// The info page behind the "i" on home: what bitchat's Info tab explains, in plain words.
struct BrandInfosView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private let features: [(icon: String, title: LocalizedStringKey, body: LocalizedStringKey)] = [
        ("dot.radiowaves.left.and.right", "brand.info.offline", "brand.info.offline.body"),
        ("lock.fill", "brand.info.encrypted", "brand.info.encrypted.body"),
        ("point.3.connected.trianglepath.dotted", "brand.info.relay", "brand.info.relay.body"),
        ("network", "brand.info.bridge", "brand.info.bridge.body"),
        ("star.fill", "brand.info.favorites", "brand.info.favorites.body"),
        ("globe", "brand.info.rooms", "brand.info.rooms.body"),
        ("at", "brand.info.mentions", "brand.info.mentions.body")
    ]

    private let privacy: [(title: LocalizedStringKey, body: LocalizedStringKey)] = [
        ("brand.info.no_account", "brand.info.no_account.body"),
        ("brand.info.no_tracking", "brand.info.no_tracking.body"),
        ("brand.info.wipe", "brand.info.wipe.body")
    ]

    /// Only the symbols Passmot's own screens show.
    private let symbols: [(icon: String, text: LocalizedStringKey)] = [
        ("dot.radiowaves.left.and.right", "brand.info.symbol.mesh"),
        ("globe", "brand.info.symbol.internet"),
        ("lock.fill", "brand.info.symbol.encrypted"),
        ("star.fill", "brand.info.symbol.favorite"),
        ("pin.fill", "brand.info.symbol.pinned"),
        ("nosign", "brand.info.symbol.blocked")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BrandInfoContent()
                    .foregroundColor(BrandSettingsStyle.text(colorScheme))
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                BrandSettingsSection("brand.info.features") {
                    ForEach(Array(features.enumerated()), id: \.offset) { index, feature in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: feature.icon)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color(red: 243/255, green: 164/255, blue: 107/255))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(BrandSettingsStyle.forest))
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(feature.title, tableName: "Brand")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(BrandSettingsStyle.text(colorScheme))
                                BrandSettingsNote(feature.body)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        if index < features.count - 1 {
                            Rectangle().fill(BrandSettingsStyle.line).frame(height: 1).padding(.leading, 56)
                        }
                    }
                }

                BrandSettingsSection("brand.info.privacy") {
                    ForEach(Array(privacy.enumerated()), id: \.offset) { index, item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title, tableName: "Brand")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(BrandSettingsStyle.text(colorScheme))
                            BrandSettingsNote(item.body)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        if index < privacy.count - 1 { BrandSettingsDivider() }
                    }
                }

                BrandSettingsSection("brand.info.symbols") {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                            HStack(spacing: 12) {
                                Image(systemName: symbol.icon)
                                    .font(.system(size: 15))
                                    .foregroundColor(BrandSettingsStyle.forest)
                                    .frame(width: 30)
                                    .accessibilityHidden(true)
                                Text(symbol.text, tableName: "Brand")
                                    .font(.system(size: 14))
                                    .foregroundColor(BrandSettingsStyle.text(colorScheme))
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .padding(.bottom, 32)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            BrandSettingsBand(title: "brand.info.title", onClose: { dismiss() })
        }
        .background(BrandSettingsStyle.page(colorScheme).ignoresSafeArea())
    }
}

// MARK: - Building blocks

enum BrandSettingsStyle {
    static let forest = Color(red: 23/255, green: 75/255, blue: 60/255)
    static let ivory = Color(red: 246/255, green: 243/255, blue: 236/255)
    static let ink = Color(red: 16/255, green: 44/255, blue: 35/255)
    static let rust = Color(red: 156/255, green: 79/255, blue: 29/255)
    static let muted = Color(red: 83/255, green: 99/255, blue: 87/255)
    static let faint = Color(red: 138/255, green: 143/255, blue: 134/255)
    static let danger = Color(red: 179/255, green: 38/255, blue: 30/255)

    static func page(_ scheme: ColorScheme) -> Color { scheme == .dark ? ink : ivory }
    static func card(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color.white.opacity(0.06) : .white }
    static func field(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color.white.opacity(0.08) : Color(red: 237/255, green: 232/255, blue: 220/255) }
    static func text(_ scheme: ColorScheme) -> Color { scheme == .dark ? ivory : ink }
    static let line = forest.opacity(0.1)
}

/// The forest band with its torn edge, as on the home screen. It stays put; pages scroll under it.
struct BrandSettingsBand: View {
    let title: LocalizedStringKey
    var onClose: (() -> Void)?
    var onBack: (() -> Void)?
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                if let onBack {
                    roundButton("chevron.left", label: "brand.settings.back", action: onBack)
                }
                Text(title, tableName: "Brand")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(BrandSettingsStyle.ivory)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if let onClose {
                    roundButton("xmark", label: "brand.settings.close", action: onClose)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 16)
            .background(BrandSettingsStyle.forest.ignoresSafeArea(edges: .top))

            Image(colorScheme == .dark ? "passmot_bandeau_bord_dark" : "passmot_bandeau_bord")
                .resizable(resizingMode: .tile)
                .frame(height: 20)
                // Overlap the band by a point so no hairline shows between them.
                .padding(.top, -1)
                .accessibilityHidden(true)
        }
    }

    private func roundButton(_ systemName: String, label: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(BrandSettingsStyle.ivory)
                .frame(width: 44, height: 44)
                .background(Circle().fill(BrandSettingsStyle.ivory.opacity(0.14)))
        }
        .accessibilityLabel(Text(label, tableName: "Brand"))
    }
}

/// An uppercase label over a white card.
struct BrandSettingsSection<Content: View>: View {
    let title: LocalizedStringKey
    let content: Content
    @Environment(\.colorScheme) private var colorScheme

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title, tableName: "Brand")
                .font(.system(size: 13, weight: .bold))
                .kerning(0.5)
                .textCase(.uppercase)
                .foregroundColor(BrandSettingsStyle.muted)
                .padding(.horizontal, 20)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0) { content }
                .background(RoundedRectangle(cornerRadius: 16).fill(BrandSettingsStyle.card(colorScheme)))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(BrandSettingsStyle.line, lineWidth: 1))
                .padding(.horizontal, 16)
        }
        .padding(.top, 18)
    }
}

struct BrandSettingsDivider: View {
    var body: some View {
        Rectangle().fill(BrandSettingsStyle.line).frame(height: 1).padding(.leading, 14)
    }
}

struct BrandSettingsNote: View {
    private let text: Text
    private let color: Color

    init(_ key: LocalizedStringKey, color: Color = BrandSettingsStyle.muted) {
        text = Text(key, tableName: "Brand")
        self.color = color
    }

    init(verbatim: String, color: Color = BrandSettingsStyle.muted) {
        text = Text(verbatim: verbatim)
        self.color = color
    }

    var body: some View {
        text
            .font(.system(size: 13))
            .foregroundColor(color)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct BrandSettingsToggle<Extra: View>: View {
    let title: LocalizedStringKey
    let hint: LocalizedStringKey
    @Binding var isOn: Bool
    let extra: Extra
    @Environment(\.colorScheme) private var colorScheme

    init(title: LocalizedStringKey, hint: LocalizedStringKey, isOn: Binding<Bool>, @ViewBuilder extra: () -> Extra) {
        self.title = title
        self.hint = hint
        _isOn = isOn
        self.extra = extra()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: $isOn) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title, tableName: "Brand")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(BrandSettingsStyle.text(colorScheme))
                    BrandSettingsNote(hint)
                }
            }
            .tint(BrandSettingsStyle.forest)
            extra
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

struct BrandSettingsLink: View {
    let title: LocalizedStringKey
    let hint: LocalizedStringKey
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title, tableName: "Brand")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(BrandSettingsStyle.text(colorScheme))
                BrandSettingsNote(hint)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(BrandSettingsStyle.muted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

extension BrandSettingsToggle where Extra == EmptyView {
    init(title: LocalizedStringKey, hint: LocalizedStringKey, isOn: Binding<Bool>) {
        self.init(title: title, hint: hint, isOn: isOn) { EmptyView() }
    }
}
