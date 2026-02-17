import SwiftUI

struct StreakView: View {
    @EnvironmentObject private var viewModel: StreakViewModel

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            ScrollView {
                VStack(spacing: 14) {
                    summaryCard

                    if viewModel.records.isEmpty {
                        Text("还没有记录，先完成一次跟练吧。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .taijiCard()
                    } else {
                        ForEach(viewModel.records) { record in
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(Self.dateFormatter.string(from: record.date))
                                        .font(.headline)
                                        .foregroundStyle(TaijiTheme.ink)
                                    Text("动作 \(record.completedCount) 个 · \(record.totalDuration) 秒")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(TaijiTheme.jade)
                            }
                            .padding(16)
                            .taijiCard()
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("打卡记录")
        .onAppear {
            viewModel.reload()
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("连续打卡 \(viewModel.currentStreak) 天")
                .font(.title3.weight(.bold))
                .foregroundStyle(TaijiTheme.ink)

            Text("今日状态: \(viewModel.todayDone ? "已完成" : "未完成")")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .taijiCard()
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
