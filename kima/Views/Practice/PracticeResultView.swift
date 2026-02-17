import SwiftUI

struct PracticeResultView: View {
    let result: PracticeResult
    let onDone: () -> Void

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            VStack(spacing: 18) {
                Image(systemName: "medal.star.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(TaijiTheme.clay)

                Text("练习完成")
                    .font(.largeTitle.weight(.bold))
                    .fontDesign(.serif)
                    .foregroundStyle(TaijiTheme.ink)

                VStack(spacing: 10) {
                    statRow(title: "完成动作", value: "\(result.completedCount) 个")
                    statRow(title: "总时长", value: "\(result.totalDuration) 秒")
                    statRow(title: "完成时间", value: Self.timeFormatter.string(from: result.finishedAt))
                }
                .padding(16)
                .taijiCard()

                Text("节奏稳定，动作连贯性更好了。继续保持。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button("返回练习页") {
                    onDone()
                }
                .buttonStyle(.plain)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(TaijiTheme.accentGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: TaijiTheme.jade.opacity(0.3), radius: 12, x: 0, y: 8)
            }
            .padding(24)
        }
        .navigationTitle("练习结果")
    }

    private func statRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(TaijiTheme.ink)
        }
        .padding(.horizontal, 4)
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()
}
