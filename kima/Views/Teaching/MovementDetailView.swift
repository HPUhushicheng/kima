import SwiftUI

struct MovementDetailView: View {
    let movement: TaijiMovement

    @State private var lineProgress: CGFloat = 0.12
    @State private var pulse = false

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    pathPreview

                    HStack(spacing: 12) {
                        BreathBadge(text: movement.breathPattern)
                        Text("建议时长: \(movement.duration) 秒")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("动作步骤")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(TaijiTheme.ink)

                        ForEach(Array(movement.steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 24, height: 24)
                                    .background(TaijiTheme.jade, in: Circle())

                                Text(step)
                                    .font(.body)
                                    .foregroundStyle(TaijiTheme.ink)

                                Spacer(minLength: 0)
                            }
                            .padding(14)
                            .taijiCard()
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(movement.name)
        .onAppear {
            withAnimation(.linear(duration: 3.2).repeatForever(autoreverses: true)) {
                lineProgress = 1
            }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                pulse.toggle()
            }
        }
    }

    private var pathPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("动作轨迹")
                .font(.title3.weight(.bold))
                .foregroundStyle(TaijiTheme.ink)

            GeometryReader { geo in
                let path = movementPath(in: CGRect(origin: .zero, size: geo.size))
                let marker = endPoint(in: geo.size)

                ZStack {
                    path
                        .stroke(TaijiTheme.ink.opacity(0.12), style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))

                    path
                        .trim(from: 0, to: lineProgress)
                        .stroke(
                            LinearGradient(
                                colors: [TaijiTheme.jade, TaijiTheme.clay],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)
                        )

                    Circle()
                        .fill(TaijiTheme.clay)
                        .frame(width: 14, height: 14)
                        .scaleEffect(pulse ? 1.25 : 0.86)
                        .shadow(color: TaijiTheme.clay.opacity(0.4), radius: 8, x: 0, y: 0)
                        .position(marker)
                }
                .padding(14)
            }
            .frame(height: 190)
            .taijiCard()
        }
    }

    private func movementPath(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.12, y: rect.height * 0.72))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.88, y: rect.height * 0.34),
            control1: CGPoint(x: rect.width * 0.23, y: rect.height * 0.1),
            control2: CGPoint(x: rect.width * 0.76, y: rect.height * 0.95)
        )
        return path
    }

    private func endPoint(in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * 0.88, y: size.height * 0.34)
    }
}
