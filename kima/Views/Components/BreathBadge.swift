import SwiftUI

struct BreathBadge: View {
    let text: String

    var body: some View {
        Text("呼吸: \(text)")
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.green.opacity(0.15))
            .clipShape(Capsule())
    }
}
