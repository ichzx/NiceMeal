import SwiftUI

struct NiceMealSuggestionChip: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(NiceMealTypography.chipLabel)
            .foregroundStyle(.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(NiceMealColor.surfacePrimary)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
            )
    }
}
