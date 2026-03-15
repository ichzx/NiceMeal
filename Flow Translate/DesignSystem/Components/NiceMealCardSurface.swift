import SwiftUI

struct NiceMealCardSurface<Content: View>: View {
    let cornerRadius: CGFloat
    let fill: Color
    let shadowOpacity: Double
    @ViewBuilder let content: Content

    init(
        cornerRadius: CGFloat = NiceMealRadius.card,
        fill: Color = NiceMealColor.elevated,
        shadowOpacity: Double = 0,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.fill = fill
        self.shadowOpacity = shadowOpacity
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
            .shadow(color: .black.opacity(shadowOpacity), radius: 12, x: 0, y: 6)
    }
}
