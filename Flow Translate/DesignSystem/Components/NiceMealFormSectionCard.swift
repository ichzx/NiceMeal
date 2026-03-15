import SwiftUI

struct NiceMealFormSectionCard<Content: View>: View {
    let title: String
    let spacing: CGFloat
    @ViewBuilder let content: Content

    init(
        title: String,
        spacing: CGFloat = NiceMealSpacing.large,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero, shadowOpacity: 0.02) {
            VStack(alignment: .leading, spacing: spacing) {
                NiceMealSectionHeader(title: title)
                content
            }
            .padding(20)
        }
    }
}
