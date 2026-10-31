import SwiftUI

/// Message bubble in the Passmot conversation style: solid apricot on the right for
/// your own messages, plain paper with a hairline on the left for everyone else.
struct BrandMessageBubble<Content: View>: View {
    let isSelf: Bool
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) private var colorScheme

    private var fill: Color {
        if isSelf { return Color(red: 243/255, green: 164/255, blue: 107/255) }
        return colorScheme == .dark ? Color(red: 29/255, green: 64/255, blue: 50/255) : .white
    }

    private var border: Color {
        colorScheme == .dark ? Color(red: 49/255, green: 81/255, blue: 63/255) : Color(red: 228/255, green: 230/255, blue: 218/255)
    }

    var body: some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(fill))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelf ? .clear : border, lineWidth: 1)
            )
            .padding(isSelf ? .leading : .trailing, 48)
            .frame(maxWidth: .infinity, alignment: isSelf ? .trailing : .leading)
            .padding(.vertical, 2)
    }
}
