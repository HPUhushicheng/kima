import SwiftUI

struct PracticeSessionView: View {
    @EnvironmentObject private var viewModel: PracticeViewModel
    @Environment(\.dismiss) private var dismiss

    let soundEnabled: Bool
    let hapticEnabled: Bool

    @State private var showResult = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            VStack(spacing: 20) {
                topStatus

                Text(viewModel.currentMovement?.name ?? "准备中")
                    .font(.title.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(TaijiTheme.ink)

                progressRing

                Text("提示音 \(soundEnabled ? "开" : "关") · 震动 \(hapticEnabled ? "开" : "关")")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                actionButtons
            }
            .padding(20)
        }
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
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse.toggle()
            }
        }
        .onChange(of: viewModel.state) { _, newState in
            if newState == .completed {
                showResult = true
            }
        }
    }

    private var topStatus: some View {
        HStack {
            Label("进度 \(viewModel.progressText)", systemImage: "circle.dotted")
            Spacer()
            Text("总进度 \(Int(viewModel.totalProgress * 100))%")
                .font(.subheadline.weight(.semibold))
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(TaijiTheme.ink)
        .padding(14)
        .taijiCard()
    }

    private var progressRing: some View {
        ZStack {
            Circle()
                .fill(TaijiTheme.surfaceGradient)
                .scaleEffect(pulse ? 1.02 : 0.95)
                .frame(width: 230, height: 230)

            Circle()
                .stroke(TaijiTheme.ink.opacity(0.14), lineWidth: 18)
                .frame(width: 210, height: 210)

            Circle()
                .trim(from: 0, to: viewModel.movementProgress)
                .stroke(
                    TaijiTheme.accentGradient,
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 210, height: 210)
                .animation(.easeInOut(duration: 0.25), value: viewModel.movementProgress)

            VStack(spacing: 6) {
                Text("\(viewModel.remainingSeconds)")
                    .font(.system(size: 68, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(TaijiTheme.ink)
                Text("秒")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            if viewModel.state == .running {
                Button("暂停") {
                    viewModel.pause()
                }
                .buttonStyle(.borderedProminent)
                .tint(TaijiTheme.clay)
            } else if viewModel.state == .paused {
                Button("继续") {
                    viewModel.resume()
                }
                .buttonStyle(.borderedProminent)
                .tint(TaijiTheme.jade)
            }

            Button("退出") {
                viewModel.exitSession()
                dismiss()
            }
            .buttonStyle(.bordered)
        }
        .font(.headline)
    }
}
