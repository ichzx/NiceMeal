import SwiftUI

struct NiceMealFloatingAddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title3.weight(.bold))
                .foregroundStyle(NiceMealColor.onAccent)
                .frame(width: 58, height: 58)
                .background(
                    Circle()
                        .fill(NiceMealColor.accent)
                        .overlay(
                            Circle()
                                .stroke(NiceMealColor.accentBorder, lineWidth: 1)
                        )
                )
                .shadow(color: .black.opacity(0.15), radius: 14, x: 0, y: 8)
        }
        .accessibilityLabel("Add meal")
        .accessibilityHint("Create a new meal record")
    }
}
