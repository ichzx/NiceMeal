import SwiftUI

struct NiceMealSectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(NiceMealTypography.sectionLabel)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            Spacer(minLength: 0)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(NiceMealColor.accent)
            }
        }
    }
}
