import SwiftUI

struct NiceMealMacroMeter: View {
    let macro: MealMacro
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: NiceMealSpacing.xSmall) {
            HStack {
                Text(macro.kind.title)
                    .font(NiceMealTypography.chipLabel)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)

                Text("\(macro.grams)g")
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(uiColor: .quaternarySystemFill))
                        .accessibilityHidden(true)

                    Capsule()
                        .fill(macro.kind.color.opacity(0.88))
                        .frame(width: max(18, proxy.size.width * macro.share))
                        .accessibilityHidden(true)
                }
            }
            .frame(height: dynamicTypeSize.isAccessibilitySize ? 10 : 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(macro.kind.title)
        .accessibilityValue("\(macro.grams) grams")
    }
}
