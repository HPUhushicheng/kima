import SwiftUI

struct PracticeResultView: View {
    let result: PracticeResult
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("练习完成")
                .font(.largeTitle.weight(.bold))

            statRow(title: "完成动作", value: "\(result.completedCount) 个")
            statRow(title: "总时长", value: "\(result.totalDuration) 秒")
            statRow(title: "完成时间", value: Self.timeFormatter.string(from: result.finishedAt))

            Text("节奏稳定，动作连续性不错。")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button("返回练习页") {
                onDone()
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 12)
        }
        .padding(24)
        .navigationTitle("练习结果")
    }

    private func statRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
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
