import Combine
import SwiftUI

struct NiceMealBannerMessage: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String
}

@MainActor
final class NiceMealBannerController: ObservableObject {
    @Published private(set) var message: NiceMealBannerMessage?

    private var dismissTask: Task<Void, Never>?

    func show(
        title: String,
        systemImage: String,
        autoDismissAfter delay: Duration = .seconds(1.8)
    ) {
        let nextMessage = NiceMealBannerMessage(title: title, systemImage: systemImage)
        dismissTask?.cancel()
        message = nextMessage

        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: delay)

            guard !Task.isCancelled else {
                return
            }

            await MainActor.run {
                guard self?.message?.id == nextMessage.id else {
                    return
                }

                self?.message = nil
            }
        }
    }

    func show(_ mutation: MealMutationEvent) {
        show(title: mutation.bannerTitle, systemImage: mutation.bannerSystemImage)
    }

    deinit {
        dismissTask?.cancel()
    }
}

struct NiceMealTransientBanner: View {
    let message: NiceMealBannerMessage

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: message.systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(NiceMealColor.onAccent)

            Text(message.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(NiceMealColor.onAccent)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            Capsule(style: .continuous)
                .fill(NiceMealColor.accent)
        )
        .overlay(
            Capsule(style: .continuous)
                .stroke(NiceMealColor.accentBorder, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message.title)
    }
}

private struct NiceMealBannerOverlayModifier: ViewModifier {
    @ObservedObject var controller: NiceMealBannerController
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let message = controller.message {
                    NiceMealTransientBanner(message: message)
                        .padding(.top, 8)
                        .transition(reduceMotion ? .identity : .move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.9), value: controller.message?.id)
    }
}

extension View {
    func niceMealBannerOverlay(using controller: NiceMealBannerController) -> some View {
        modifier(NiceMealBannerOverlayModifier(controller: controller))
    }
}
