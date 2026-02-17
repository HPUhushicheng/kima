import SwiftUI

struct HomeTeachingView: View {
    @EnvironmentObject private var viewModel: TeachingViewModel
    @EnvironmentObject private var streakViewModel: StreakViewModel

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    heroCard

                    Text("动作清单")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(TaijiTheme.ink)

                    ForEach(viewModel.movements) { movement in
                        NavigationLink(value: movement) {
                            movementCard(movement)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
                .padding(.bottom, 16)
            }
        }
        .navigationTitle("太极教学")
        .navigationDestination(for: TaijiMovement.self) { movement in
            MovementDetailView(movement: movement)
        }
        .onAppear {
            streakViewModel.reload()
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("以慢制快，形意合一")
                .font(.title2.weight(.bold))
                .fontDesign(.serif)

            Text("先学动作路径，再跟节奏练习。今天也来完成一次太极打卡。")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.92))

            HStack(spacing: 10) {
                statPill(title: "动作", value: "\(viewModel.movements.count)")
                statPill(title: "连续", value: "\(streakViewModel.currentStreak) 天")
                statPill(title: "今日", value: streakViewModel.todayDone ? "已练" : "未练")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [TaijiTheme.jade.opacity(0.93), TaijiTheme.ink.opacity(0.88)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .foregroundStyle(.white)
        .shadow(color: TaijiTheme.ink.opacity(0.22), radius: 24, x: 0, y: 12)
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.74))
            Text(value)
                .font(.subheadline.weight(.bold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func movementCard(_ movement: TaijiMovement) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(TaijiTheme.accentGradient)
                    .frame(width: 46, height: 46)

                Text("L\(movement.level)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(movement.name)
                    .font(.headline)
                    .foregroundStyle(TaijiTheme.ink)
                Text("建议时长 \(movement.duration) 秒")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "arrow.up.forward.circle.fill")
                .font(.title3)
                .foregroundStyle(TaijiTheme.clay)
        }
        .padding(16)
        .taijiCard()
    }
}
