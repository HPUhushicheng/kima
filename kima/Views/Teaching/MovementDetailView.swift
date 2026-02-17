import SwiftUI

struct MovementDetailView: View {
    let movement: TaijiMovement

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                pathPreview

                HStack(spacing: 12) {
                    BreathBadge(text: movement.breathPattern)
                    Text("建议时长: \(movement.duration) 秒")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("动作步骤")
                        .font(.title3.weight(.semibold))

                    ForEach(Array(movement.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1).")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(step)
                                .font(.body)
                        }
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle(movement.name)
    }

    private var pathPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("动作轨迹")
                .font(.title3.weight(.semibold))

            GeometryReader { geo in
                Path { path in
                    let width = geo.size.width
                    let height = geo.size.height
                    path.move(to: CGPoint(x: width * 0.12, y: height * 0.7))
                    path.addCurve(
                        to: CGPoint(x: width * 0.88, y: height * 0.35),
                        control1: CGPoint(x: width * 0.25, y: height * 0.15),
                        control2: CGPoint(x: width * 0.75, y: height * 0.95)
                    )
                }
                .trim(from: 0, to: 1)
                .stroke(
                    LinearGradient(
                        colors: [.green.opacity(0.7), .blue.opacity(0.7)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)
                )
                .padding(14)
            }
            .frame(height: 180)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.gray.opacity(0.12))
            )
        }
    }
}
