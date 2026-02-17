import SwiftUI

struct StreakView: View {
    @EnvironmentObject private var viewModel: StreakViewModel

    var body: some View {
        List {
            Section("统计") {
                Text("连续打卡: \(viewModel.currentStreak) 天")
                Text("今日状态: \(viewModel.todayDone ? "已完成" : "未完成")")
            }

            Section("历史记录") {
                if viewModel.records.isEmpty {
                    Text("还没有记录，先完成一次跟练吧。")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.records) { record in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(Self.dateFormatter.string(from: record.date))
                                .font(.headline)
                            Text("动作 \(record.completedCount) 个 · \(record.totalDuration) 秒")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("打卡记录")
        .onAppear {
            viewModel.reload()
        }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
