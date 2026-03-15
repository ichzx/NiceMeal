import SwiftUI

struct NiceMealCardSurface<Content: View>: View {
    let cornerRadius: CGFloat
    let fill: Color
    let stroke: Color
    let lineWidth: CGFloat
    @ViewBuilder let content: Content

    init(
        cornerRadius: CGFloat = NiceMealRadius.card,
        fill: Color = NiceMealColor.elevated,
        stroke: Color = NiceMealColor.strokeSubtle,
        lineWidth: CGFloat = 1,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.fill = fill
        self.stroke = stroke
        self.lineWidth = lineWidth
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
                    .stroke(stroke, lineWidth: lineWidth)
            )
    }
}
