import SwiftUI

enum TaijiTheme {
    static let ink = Color(red: 0.13, green: 0.18, blue: 0.22)
    static let jade = Color(red: 0.16, green: 0.45, blue: 0.38)
    static let moss = Color(red: 0.35, green: 0.56, blue: 0.34)
    static let sand = Color(red: 0.95, green: 0.92, blue: 0.84)
    static let clay = Color(red: 0.79, green: 0.55, blue: 0.34)
    static let mist = Color(red: 0.86, green: 0.90, blue: 0.89)

    static let surfaceGradient = LinearGradient(
        colors: [Color.white.opacity(0.82), mist.opacity(0.55)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let pageGradient = LinearGradient(
        colors: [sand.opacity(0.88), mist.opacity(0.72), Color.white.opacity(0.9)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentGradient = LinearGradient(
        colors: [jade, moss],
        startPoint: .leading,
        endPoint: .trailing
    )
}

struct TaijiAmbientBackground: View {
    @State private var drifting = false

    var body: some View {
        ZStack {
            TaijiTheme.pageGradient
                .ignoresSafeArea()

            Circle()
                .fill(TaijiTheme.jade.opacity(0.12))
                .frame(width: 220, height: 220)
                .blur(radius: 6)
                .offset(x: drifting ? -120 : -60, y: drifting ? -280 : -220)

            Circle()
                .fill(TaijiTheme.clay.opacity(0.13))
                .frame(width: 260, height: 260)
                .blur(radius: 10)
                .offset(x: drifting ? 150 : 95, y: drifting ? 260 : 210)

            Circle()
                .fill(TaijiTheme.moss.opacity(0.1))
                .frame(width: 180, height: 180)
                .blur(radius: 8)
                .offset(x: drifting ? 165 : 120, y: drifting ? -320 : -250)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                drifting.toggle()
            }
        }
    }
}

struct TaijiCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(TaijiTheme.surfaceGradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.65), lineWidth: 1)
            )
            .shadow(color: TaijiTheme.ink.opacity(0.1), radius: 18, x: 0, y: 10)
    }
}

extension View {
    func taijiCard() -> some View {
        modifier(TaijiCardModifier())
    }
}
