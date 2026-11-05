import SwiftUI

/// First-launch welcome: what Passmot is, then the name people see.
/// Shown once; it only sets the nickname and never starts or gates a service.
struct BrandOnboardingView: View {
    let onFinish: (String?) -> Void

    @State private var step = 0
    @State private var name = ""
    @FocusState private var nameFocused: Bool

    private let forest = Color(red: 23/255, green: 75/255, blue: 60/255)
    private let ivory = Color(red: 246/255, green: 243/255, blue: 236/255)

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 8) {
                ForEach(0..<2) { index in
                    Circle()
                        .fill(index == step ? forest : forest.opacity(0.25))
                        .frame(width: index == step ? 10 : 8, height: index == step ? 10 : 8)
                }
            }
            .accessibilityHidden(true)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Group {
                        if step == 0 {
                            Image("passmot_illustration_mains_transmission")
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity, maxHeight: 220)
                        } else {
                            BrandNameNote(name: name)
                                .frame(maxHeight: 196)
                                .frame(maxWidth: .infinity)
                                .padding(12)
                                // The ivory note needs a tinted backdrop to stand out from the ivory screen.
                                .background(RoundedRectangle(cornerRadius: 20).fill(forest.opacity(0.12)))
                        }
                    }
                    .accessibilityHidden(true)
                    Text(step == 0 ? "brand.welcome.title" : "brand.name.title", tableName: "Brand")
                        .font(.largeTitle.weight(.heavy))
                        .foregroundColor(forest)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(step == 0 ? "brand.welcome.body" : "brand.name.body", tableName: "Brand")
                        .font(.body)
                        .foregroundColor(forest)
                        .fixedSize(horizontal: false, vertical: true)
                    if step == 1 {
                        TextField(String(localized: "brand.name.label", table: "Brand"), text: $name)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .focused($nameFocused)
                            .onSubmit(finish)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 52)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(forest.opacity(0.3)))
                            .foregroundColor(forest)
                            .onChange(of: name) { value in
                                if value.count > 24 { name = String(value.prefix(24)) }
                            }
                    }
                }
            }

            Button(action: step == 0 ? { step = 1; nameFocused = true } : finish) {
                Text(step == 0 ? "brand.welcome.action" : "brand.name.action", tableName: "Brand")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .foregroundColor(ivory)
                    .background(Capsule().fill(forest))
            }
            if step == 1 {
                Button { name = BrandNicknames.random(current: name) } label: {
                    Label {
                        Text("brand.name.random", tableName: "Brand")
                    } icon: {
                        Image(systemName: "dice")
                    }
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundColor(forest)
                }
            }
        }
        .padding(24)
        .background(ivory.ignoresSafeArea())
        .environment(\.colorScheme, .light)
    }

    private func finish() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        onFinish(trimmed.isEmpty ? nil : trimmed)
    }
}
