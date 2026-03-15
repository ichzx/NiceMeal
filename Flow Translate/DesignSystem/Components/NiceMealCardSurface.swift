import SwiftUI

struct NiceMealCardSurface<Content: View>: View {
    let cornerRadius: CGFloat
    let fill: Color
    @ViewBuilder let content: Content

    init(
        cornerRadius: CGFloat = NiceMealRadius.card,
        fill: Color = NiceMealColor.elevated,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.fill = fill
        self.content = content()
    }

    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
            )
    }
}
