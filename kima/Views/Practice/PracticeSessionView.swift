import SwiftUI

struct PracticeSessionView: View {
    @EnvironmentObject private var viewModel: PracticeViewModel
    @Environment(\.dismiss) private var dismiss

    let soundEnabled: Bool
    let hapticEnabled: Bool

    @State private var showResult = false

    var body: some View {
        VStack(spacing: 24) {
            Text("进度 \(viewModel.progressText)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            Text(viewModel.currentMovement?.name ?? "准备中")
                .font(.largeTitle.weight(.bold))

            Text("\(viewModel.remainingSeconds)")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .monospacedDigit()

            Text("提示音 \(soundEnabled ? "开" : "关") · 震动 \(hapticEnabled ? "开" : "关")")
                .font(.footnote)
                .foregroundStyle(.secondary)

            actionButtons
        }
        .padding(24)
        .navigationTitle("跟练中")
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $showResult) {
            if let result = viewModel.lastResult {
                PracticeResultView(result: result) {
                    showResult = false
                    viewModel.exitSession()
                    dismiss()
                }
            } else {
                Text("没有可展示的结果")
                    .font(.headline)
            }
        }
        .onChange(of: viewModel.state) { _, newState in
            if newState == .completed {
                showResult = true
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 16) {
            if viewModel.state == .running {
                Button("暂停") {
                    viewModel.pause()
                }
                .buttonStyle(.borderedProminent)
            } else if viewModel.state == .paused {
                Button("继续") {
                    viewModel.resume()
                }
                .buttonStyle(.borderedProminent)
            }

            Button("退出") {
                viewModel.exitSession()
                dismiss()
            }
            .buttonStyle(.bordered)
        }
    }
}
