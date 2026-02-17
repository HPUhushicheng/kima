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
        Form {
            Section("练习方案") {
                Picker("动作数量", selection: $selectedPlan) {
                    ForEach(PracticePlanOption.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                Text("将依次播放 \(selectedPlan.rawValue) 个动作，完成后给出结果反馈。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Section("提示设置") {
                Toggle("提示音", isOn: $soundEnabled)
                Toggle("轻震动", isOn: $hapticEnabled)
            }

            Section("打卡概览") {
                Text("今日状态: \(streakViewModel.todayDone ? "已完成" : "未完成")")
                Text("连续打卡: \(streakViewModel.currentStreak) 天")

                Button("查看打卡记录") {
                    showStreak = true
                }
            }

            Section {
                Button("开始跟练") {
                    practiceViewModel.start(plan: selectedPlan, source: teachingViewModel.movements)
                    showSession = practiceViewModel.state == .running
                }
                .font(.headline)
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
}
