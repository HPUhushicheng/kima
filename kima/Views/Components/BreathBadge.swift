import SwiftUI

struct BreathBadge: View {
    let text: String

    var body: some View {
        Text(L10n.f("teaching.detail.breath", "Breath · %@", text))
            .font(.footnote.weight(.semibold))
            .foregroundStyle(TaijiTheme.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(TaijiTheme.sand.opacity(0.75), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(TaijiTheme.clay.opacity(0.35), lineWidth: 1)
            )
    }
}
