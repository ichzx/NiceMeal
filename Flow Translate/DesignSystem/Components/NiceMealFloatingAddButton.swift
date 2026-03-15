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
        }
        .accessibilityLabel("Add meal")
        .accessibilityHint("Create a new meal record")
    }
}
