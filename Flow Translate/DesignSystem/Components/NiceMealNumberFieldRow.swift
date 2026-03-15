import SwiftUI

struct NiceMealNumberFieldRow: View {
    let title: String
    @Binding var value: Int
    var unit: String?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 10) {
                    Text(title)
                        .font(.subheadline.weight(.medium))

                    numberInput(alignment: .leading)
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(title)
                        .font(.subheadline.weight(.medium))

                    Spacer(minLength: 0)

                    numberInput(alignment: .trailing)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(unit == nil ? title : "\(title), \(unit!)")
        .accessibilityValue("\(value)")
    }

    private func numberInput(alignment: Alignment) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            TextField(title, value: $value, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
                .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : 88, alignment: alignment)
                .textFieldStyle(.roundedBorder)

            if let unit {
                Text(unit)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
