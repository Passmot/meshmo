import SwiftUI

/// Local, revisitable product help. Does not gate or activate any service.
struct BrandInfoContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image("BrandHandoff")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 240, maxHeight: 160)
                .accessibilityHidden(true)
            Text(verbatim: BrandConfig.displayName).font(.headline)
            Text("brand.intro.body", tableName: "Brand")
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
