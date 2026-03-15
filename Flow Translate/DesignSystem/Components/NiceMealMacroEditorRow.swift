import SwiftUI

struct NiceMealMacroEditorRow: View {
    let title: String
    let tint: Color
    let share: CGFloat
    @Binding var value: Int
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 10) {
                    Text(title)
                        .font(.subheadline.weight(.medium))

                    HStack(spacing: 12) {
                        Stepper("", value: $value, in: 0...200, step: 2)
                            .labelsHidden()

                        Text("\(value)g")
                            .font(.caption.weight(.semibold))
                            .monospacedDigit()
                    }
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(title)
                        .font(.subheadline.weight(.medium))

                    Spacer(minLength: 0)

                    Stepper("", value: $value, in: 0...200, step: 2)
                        .labelsHidden()

                    Text("\(value)g")
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .frame(minWidth: 40, alignment: .trailing)
                }
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(uiColor: .quaternarySystemFill))
                        .accessibilityHidden(true)

                    Capsule()
                        .fill(tint)
                        .frame(width: max(20, proxy.size.width * share))
                        .accessibilityHidden(true)
                }
            }
            .frame(height: 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(value) grams")
    }
}
