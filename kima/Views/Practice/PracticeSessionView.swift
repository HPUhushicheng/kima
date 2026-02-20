import SwiftUI

struct PracticeSessionView: View {
    @EnvironmentObject private var viewModel: PracticeViewModel
    @Environment(\.dismiss) private var dismiss

    private let frameRepository = PostureFrameRepository.shared

    let soundEnabled: Bool
    let hapticEnabled: Bool

    @State private var showResult = false
    @State private var showExitConfirm = false
    @State private var sessionErrorMessage: String?

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            Group {
                switch sessionPhase {
                case .loading:
                    statusView(
                        title: L10n.tr("practice.session.state.loading.title", "Preparing session"),
                        subtitle: L10n.tr("practice.session.state.loading.subtitle", "Loading current movement..."),
                        icon: "hourglass"
                    ) {
                        ProgressView()
                    }
                case .empty:
                    statusView(
                        title: L10n.tr("practice.session.state.empty.title", "No active session"),
                        subtitle: L10n.tr("practice.session.state.empty.subtitle", "Return to setup and start again."),
                        icon: "figure.mind.and.body"
                    ) {
                        Button(L10n.tr("practice.session.back_to_setup", "Back to Setup")) {
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                case .error(let message):
                    statusView(
                        title: L10n.tr("practice.session.state.error.title", "Session state error"),
                        subtitle: message,
                        icon: "xmark.octagon"
                    ) {
                        Button(L10n.tr("practice.session.exit_and_back", "Exit and Return")) {
                            viewModel.exitSession()
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                case .active:
                    activeSessionView
                case .completed:
                    statusView(
                        title: L10n.tr("practice.session.state.completed.title", "Practice completed"),
                        subtitle: L10n.tr("practice.session.state.completed.subtitle", "View results or return to start another session."),
                        icon: "checkmark.seal"
                    ) {
                        VStack(spacing: 10) {
                            Button(L10n.tr("practice.session.view_result", "View Result")) {
                                showResult = true
                            }
                            .buttonStyle(.borderedProminent)

                            Button(L10n.tr("practice.session.back_to_practice", "Back to Practice")) {
                                viewModel.exitSession()
                                dismiss()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }
            .padding(.top, 8)
            .padding(20)
        }
        .navigationTitle(L10n.tr("practice.session.title", "Session"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(L10n.tr("common.exit", "Exit")) {
                    showExitConfirm = true
                }
            }
        }
        .navigationDestination(isPresented: $showResult) {
            if let result = viewModel.lastResult {
                PracticeResultView(result: result, completedMovements: viewModel.queue) {
                    showResult = false
                    viewModel.exitSession()
                    dismiss()
                }
            } else {
                statusView(
                    title: L10n.tr("practice.session.result_missing.title", "Result missing"),
                    subtitle: L10n.tr("practice.session.result_missing.subtitle", "Session ended but no result is available."),
                    icon: "exclamationmark.triangle"
                ) {
                    Button(L10n.tr("practice.session.back_to_setup", "Back to Setup")) {
                        viewModel.exitSession()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .onChange(of: viewModel.state) { _, newState in
            guard newState == .completed else { return }
            if viewModel.lastResult != nil {
                showResult = true
            } else {
                sessionErrorMessage = L10n.tr("practice.session.error.result_not_ready", "Practice finished but result is not generated yet.")
            }
        }
        .alert(L10n.tr("practice.session.alert.exit.title", "Confirm exit"), isPresented: $showExitConfirm) {
            Button(L10n.tr("practice.session.alert.exit.continue", "Continue"), role: .cancel) {}
            Button(L10n.tr("common.exit", "Exit"), role: .destructive) {
                viewModel.exitSession()
                dismiss()
            }
        } message: {
            Text(L10n.tr("practice.session.alert.exit.message", "This session will end if you exit."))
        }
        .alert(L10n.tr("practice.session.alert.error.title", "Session error"), isPresented: sessionErrorBinding) {
            Button(L10n.tr("common.ok", "OK"), role: .cancel) {}
        } message: {
            Text(sessionErrorMessage ?? L10n.tr("common.error.unknown", "Unknown error"))
        }
    }

    private var activeSessionView: some View {
        VStack(spacing: 18) {
            topStatus

            Text(viewModel.currentMovement?.localizedName ?? L10n.tr("common.preparing", "Preparing"))
                .font(.title.bold())
                .fontDesign(.serif)
                .foregroundStyle(TaijiTheme.ink)
                .multilineTextAlignment(.center)
                .id(viewModel.currentMovement?.id)
                .transition(.opacity.combined(with: .scale(scale: 0.95)))

            frameStage

            Text(L10n.f("practice.session.prompt_status", "Sound %@ · Haptics %@", soundEnabled ? L10n.tr("common.on", "On") : L10n.tr("common.off", "Off"), hapticEnabled ? L10n.tr("common.on", "On") : L10n.tr("common.off", "Off")))
                .font(.footnote)
                .foregroundStyle(.secondary)

            actionButtons
        }
        .animation(.easeOut(duration: 0.25), value: viewModel.currentIndex)
    }

    private var topStatus: some View {
        HStack {
            Label(L10n.f("practice.session.progress", "Progress %@", viewModel.progressText), systemImage: "circle.dotted")
            Spacer()
            Text(L10n.f("practice.session.total_progress", "Total %d%%", Int(viewModel.totalProgress * 100)))
                .font(.subheadline.weight(.semibold))
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(TaijiTheme.ink)
        .padding(14)
        .taijiCard()
    }

    private var frameStage: some View {
        VStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(TaijiTheme.surfaceGradient)

                if let movement = viewModel.currentMovement {
                    let frames = frameRepository.frames(for: movement)

                    if frameRepository.validation(for: movement) == .ready, !frames.isEmpty {
                        PostureFramePlayer(
                            frameURLs: frames,
                            mode: .synced(progress: viewModel.movementProgress),
                            placeholderTitle: L10n.tr("posture.placeholder.detail", "No posture frame")
                        )
                        .padding(14)
                        .id(movement.id)
                        .transition(.opacity)
                    } else {
                        missingFrameHint
                    }
                } else {
                    ProgressView()
                }
            }
            .frame(height: 300)

            countdownRing
        }
        .padding(14)
        .taijiCard()
    }

    private var countdownRing: some View {
        ZStack {
            Circle()
                .stroke(TaijiTheme.ink.opacity(0.14), lineWidth: 14)
                .frame(width: 148, height: 148)

            Circle()
                .trim(from: 0, to: viewModel.movementProgress)
                .stroke(
                    TaijiTheme.accentGradient,
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 148, height: 148)

            VStack(spacing: 2) {
                Text("\(viewModel.remainingSeconds)")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(TaijiTheme.ink)
                Text(L10n.tr("common.unit.seconds.short", "sec"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 148, height: 148)
        .padding(4)
        .background(
            Circle()
                .fill(.ultraThinMaterial)
        )
        .animation(.easeInOut(duration: 0.25), value: viewModel.movementProgress)
    }

    private var missingFrameHint: some View {
        VStack(spacing: 10) {
            Image(systemName: "photo.badge.exclamationmark")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(L10n.tr("practice.session.frame_missing.title", "Current movement frame is missing"))
                .font(.subheadline.weight(.semibold))
            Text(L10n.tr("practice.session.frame_missing.subtitle", "Countdown and flow will continue. You can check text steps in teaching page."))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
    }

    @ViewBuilder
    private var actionButtons: some View {
        HStack(spacing: 12) {
            if viewModel.state == .running {
                Button(L10n.tr("common.pause", "Pause")) {
                    viewModel.pause()
                }
                .buttonStyle(.borderedProminent)
                .tint(TaijiTheme.clay)
            } else if viewModel.state == .paused {
                Button(L10n.tr("common.resume", "Resume")) {
                    viewModel.resume()
                }
                .buttonStyle(.borderedProminent)
                .tint(TaijiTheme.jade)
            }

            Button(L10n.tr("common.exit", "Exit")) {
                showExitConfirm = true
            }
            .buttonStyle(.bordered)
        }
        .font(.headline)
    }

    private var sessionErrorBinding: Binding<Bool> {
        Binding(
            get: { sessionErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    sessionErrorMessage = nil
                }
            }
        )
    }

    private var sessionPhase: SessionPhase {
        if let message = sessionErrorMessage {
            return .error(message)
        }

        if viewModel.remainingSeconds < 0 {
            return .error(L10n.tr("practice.session.error.negative_timer", "Remaining time is below 0. State is inconsistent."))
        }

        switch viewModel.state {
        case .idle:
            return .empty
        case .running, .paused:
            if viewModel.queue.isEmpty {
                return .empty
            }
            if viewModel.currentMovement == nil {
                return .loading
            }
            return .active
        case .completed:
            if viewModel.lastResult == nil {
                return .error(L10n.tr("practice.session.error.result_not_ready", "Practice finished but result is not generated yet."))
            }
            return .completed
        }
    }

    @ViewBuilder
    private func statusView<Action: View>(
        title: String,
        subtitle: String,
        icon: String,
        @ViewBuilder action: () -> Action
    ) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.headline)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            action()
        }
        .padding(24)
        .taijiCard()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private enum SessionPhase {
    case loading
    case empty
    case error(String)
    case active
    case completed
}
