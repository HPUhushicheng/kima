import SwiftUI

struct PracticeSetupView: View {
    @EnvironmentObject private var teachingViewModel: TeachingViewModel
    @EnvironmentObject private var practiceViewModel: PracticeViewModel
    @EnvironmentObject private var streakViewModel: StreakViewModel

    @State private var selectedPlan: PracticePlanOption = .four
    @State private var showSession = false
    @State private var showStreak = false

    @AppStorage("practice_sound_enabled") private var soundEnabled = true
    @AppStorage("practice_haptic_enabled") private var hapticEnabled = true

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            ScrollView {
                VStack(spacing: 18) {
                    practiceHero
                    planCard
                    settingsCard
                    streakCard
                    startButton
                }
                .padding(20)
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("太极练习")
        .navigationDestination(isPresented: $showSession) {
            PracticeSessionView(soundEnabled: soundEnabled, hapticEnabled: hapticEnabled)
        }
        .navigationDestination(isPresented: $showStreak) {
            StreakView()
        }
        .onAppear {
            streakViewModel.reload()
        }
    }

    private var practiceHero: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("跟练模式")
                .font(.title2.weight(.bold))
                .fontDesign(.serif)
                .foregroundStyle(.white)

            Text("选择 4 式或 8 式，按动作节奏完成一次完整练习。")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))

            Text("今日 \(streakViewModel.todayDone ? "已打卡" : "待打卡")")
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.2), in: Capsule())
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [TaijiTheme.ink.opacity(0.88), TaijiTheme.jade.opacity(0.92)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: TaijiTheme.ink.opacity(0.2), radius: 18, x: 0, y: 8)
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("练习方案")
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            Picker("动作数量", selection: $selectedPlan) {
                ForEach(PracticePlanOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)

            Text("将依次播放 \(selectedPlan.rawValue) 个动作，完成后自动进入结果页。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .taijiCard()
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("提示设置")
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            Toggle("提示音", isOn: $soundEnabled)
            Toggle("轻震动", isOn: $hapticEnabled)
        }
        .padding(16)
        .taijiCard()
    }

    private var streakCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("打卡概览")
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)
            Text("连续打卡: \(streakViewModel.currentStreak) 天")
            Text("今日状态: \(streakViewModel.todayDone ? "已完成" : "未完成")")

            Button("查看打卡记录") {
                showStreak = true
            }
            .font(.subheadline.weight(.semibold))
        }
        .padding(16)
        .taijiCard()
    }

    private var startButton: some View {
        Button {
            practiceViewModel.start(plan: selectedPlan, source: teachingViewModel.movements)
            showSession = practiceViewModel.state == .running
        } label: {
            HStack {
                Image(systemName: "play.fill")
                Text("开始跟练")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(TaijiTheme.accentGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: TaijiTheme.jade.opacity(0.3), radius: 12, x: 0, y: 8)
        .disabled(teachingViewModel.movements.isEmpty)
        .opacity(teachingViewModel.movements.isEmpty ? 0.55 : 1)
    }
}
