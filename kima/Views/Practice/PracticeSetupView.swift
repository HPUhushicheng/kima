import SwiftUI

struct PracticeSetupView: View {
    @EnvironmentObject private var teachingViewModel: TeachingViewModel
    @EnvironmentObject private var practiceViewModel: PracticeViewModel
    @EnvironmentObject private var streakViewModel: StreakViewModel

    private let frameRepository = PostureFrameRepository.shared

    @State private var selectedPlan: PracticePlanOption = .four
    @State private var setupPhase: SetupPhase = .loading
    @State private var showSession = false
    @State private var showStreak = false

    @State private var startErrorMessage: String?
    @State private var showReplaceSessionConfirm = false
    @State private var showResetPreferenceConfirm = false

    @AppStorage("practice_sound_enabled") private var soundEnabled = true
    @AppStorage("practice_haptic_enabled") private var hapticEnabled = true

    private var selectedMovements: [TaijiMovement] {
        Array(teachingViewModel.movements.prefix(selectedPlan.rawValue))
    }

    private var unavailableMovements: [TaijiMovement] {
        selectedMovements.filter { frameRepository.validation(for: $0) != .ready }
    }

    private var canStartPractice: Bool {
        guard case .content = setupPhase else { return false }
        return selectedMovements.count == selectedPlan.rawValue && unavailableMovements.isEmpty
    }

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            ScrollView {
                VStack(spacing: 18) {
                    practiceHero

                    switch setupPhase {
                    case .loading:
                        loadingCard
                    case .empty:
                        stateCard(
                            title: L10n.tr("practice.setup.state.empty.title", "No movements available"),
                            subtitle: L10n.tr("practice.setup.state.empty.subtitle", "Check movement data and try again."),
                            icon: "tray"
                        ) {
                            Button(L10n.tr("common.reload", "Reload")) {
                                refreshAll()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    case .error(let message):
                        stateCard(
                            title: L10n.tr("practice.setup.state.error.title", "Movement data error"),
                            subtitle: message,
                            icon: "exclamationmark.triangle"
                        ) {
                            Button(L10n.tr("common.retry", "Retry")) {
                                refreshAll()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    case .content:
                        planCard
                        previewCard
                        settingsCard
                        streakCard
                        startButton
                    }
                }
                .padding(20)
                .padding(.bottom, 20)
            }
        }
        .navigationTitle(L10n.tr("practice.setup.title", "Practice"))
        .navigationDestination(isPresented: $showSession) {
            PracticeSessionView(soundEnabled: soundEnabled, hapticEnabled: hapticEnabled)
        }
        .navigationDestination(isPresented: $showStreak) {
            StreakView()
        }
        .task {
            guard case .loading = setupPhase else { return }
            refreshAll()
        }
        .refreshable {
            refreshAll()
        }
        .alert(L10n.tr("practice.setup.alert.cannot_start.title", "Cannot start practice"), isPresented: startErrorBinding) {
            Button(L10n.tr("common.ok", "OK"), role: .cancel) {}
        } message: {
            Text(startErrorMessage ?? L10n.tr("common.error.unknown", "Unknown error"))
        }
        .alert(L10n.tr("practice.setup.alert.replace.title", "Current session not finished"), isPresented: $showReplaceSessionConfirm) {
            Button(L10n.tr("practice.setup.alert.replace.continue", "Continue current session"), role: .cancel) {}
            Button(L10n.tr("practice.setup.alert.replace.restart", "Restart"), role: .destructive) {
                startPractice(forceReplace: true)
            }
        } message: {
            Text(L10n.tr("practice.setup.alert.replace.message", "Restarting will end and replace the current session progress."))
        }
        .alert(L10n.tr("practice.setup.alert.reset_pref.title", "Reset prompt settings"), isPresented: $showResetPreferenceConfirm) {
            Button(L10n.tr("common.cancel", "Cancel"), role: .cancel) {}
            Button(L10n.tr("common.reset", "Reset"), role: .destructive) {
                soundEnabled = true
                hapticEnabled = true
            }
        } message: {
            Text(L10n.tr("practice.setup.alert.reset_pref.message", "Sound and vibration will be restored to enabled by default."))
        }
    }

    private var practiceHero: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.tr("practice.setup.hero.title", "Guided Practice"))
                .font(.title2.weight(.bold))
                .fontDesign(.serif)
                .foregroundStyle(.white)

            Text(L10n.tr("practice.setup.hero.subtitle", "Choose 4 or 8 forms and complete a full guided session."))
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))

            Text(L10n.f("practice.setup.hero.today", "Today: %@", streakViewModel.todayDone ? L10n.tr("common.status.checked_in", "Checked in") : L10n.tr("common.status.pending", "Pending")))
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

    private var loadingCard: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text(L10n.tr("practice.setup.loading", "Loading movement data..."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .taijiCard()
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.tr("practice.setup.plan.title", "Practice Plan"))
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            Picker(L10n.tr("practice.setup.plan.count", "Movement count"), selection: $selectedPlan) {
                ForEach([PracticePlanOption.four, .eight], id: \.id) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)

            if unavailableMovements.isEmpty {
                Text(L10n.f("practice.setup.plan.ready", "You will complete %d forms and then view results.", selectedPlan.rawValue))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text(L10n.f("practice.setup.plan.blocked", "%d movements are missing frame assets. Cannot start yet.", unavailableMovements.count))
                    .font(.subheadline)
                    .foregroundStyle(.orange)
            }
        }
        .padding(16)
        .taijiCard()
    }

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.tr("practice.setup.preview.title", "Movement Preview"))
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(selectedMovements) { movement in
                        previewItem(for: movement)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(16)
        .taijiCard()
    }

    private func previewItem(for movement: TaijiMovement) -> some View {
        let frames = frameRepository.frames(for: movement)
        let validation = frameRepository.validation(for: movement)

        return VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(TaijiTheme.ink.opacity(0.08))

                PostureFramePlayer(
                    frameURLs: frames,
                    mode: .manual(index: .constant(0)),
                    placeholderTitle: L10n.tr("posture.placeholder.none", "No frame")
                )
                .padding(6)
            }
            .frame(width: 120, height: 82)

            Text(movement.localizedName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(TaijiTheme.ink)
                .lineLimit(1)

            if validation != .ready {
                Text(L10n.tr("common.resource_missing", "Missing resource"))
                    .font(.caption2)
                    .foregroundStyle(.orange)
            } else {
                Text(L10n.f("posture.frame_count", "%d frames", frames.count))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 120, alignment: .leading)
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.tr("practice.setup.settings.title", "Prompt Settings"))
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            Toggle(L10n.tr("practice.setup.settings.sound", "Sound"), isOn: $soundEnabled)
            Toggle(L10n.tr("practice.setup.settings.haptic", "Haptics"), isOn: $hapticEnabled)

            Button(L10n.tr("practice.setup.settings.reset", "Reset Prompt Settings")) {
                showResetPreferenceConfirm = true
            }
            .foregroundStyle(.red)
            .font(.subheadline.weight(.semibold))
        }
        .padding(16)
        .taijiCard()
    }

    private var streakCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(TaijiTheme.jade, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.tr("practice.setup.streak.title", "Check-in Preview"))
                        .font(.headline)
                        .foregroundStyle(TaijiTheme.ink)
                    Text(L10n.tr("practice.setup.streak.subtitle", "A little every day makes progress."))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(streakViewModel.todayDone ? L10n.tr("common.today.checked_in", "Checked in today") : L10n.tr("common.today.pending", "Pending today"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(streakViewModel.todayDone ? TaijiTheme.jade : TaijiTheme.clay)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        (streakViewModel.todayDone ? TaijiTheme.jade : TaijiTheme.clay)
                            .opacity(0.13),
                        in: Capsule()
                    )
            }

            HStack(spacing: 10) {
                streakMetricCard(
                    title: L10n.tr("streak.current.title", "Streak"),
                    value: "\(streakViewModel.currentStreak)",
                    unit: L10n.tr("common.unit.days", "days"),
                    tint: TaijiTheme.jade.opacity(0.14)
                )
                streakMetricCard(
                    title: L10n.tr("practice.setup.streak.records", "Total Records"),
                    value: "\(streakViewModel.records.count)",
                    unit: L10n.tr("common.unit.times", "times"),
                    tint: TaijiTheme.clay.opacity(0.14)
                )
            }

            Button {
                showStreak = true
            } label: {
                HStack(spacing: 6) {
                    Text(L10n.tr("practice.setup.streak.view_all", "View Full Check-in History"))
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.5), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            .foregroundStyle(TaijiTheme.ink)
        }
        .padding(16)
        .taijiCard()
    }

    private func streakMetricCard(title: String, value: String, unit: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(TaijiTheme.ink)
                Text(unit)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(tint, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var startButton: some View {
        Button {
            handleStartTap()
        } label: {
            HStack {
                Image(systemName: "play.fill")
                Text(L10n.tr("practice.setup.start", "Start Practice"))
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(TaijiTheme.accentGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: TaijiTheme.jade.opacity(0.3), radius: 12, x: 0, y: 8)
        .disabled(!canStartPractice)
        .opacity(canStartPractice ? 1 : 0.55)
    }

    private var startErrorBinding: Binding<Bool> {
        Binding(
            get: { startErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    startErrorMessage = nil
                }
            }
        )
    }

    private func refreshAll() {
        setupPhase = .loading
        teachingViewModel.reload()
        streakViewModel.reload()
        setupPhase = resolveSetupPhase(movements: teachingViewModel.movements)
    }

    private func resolveSetupPhase(movements: [TaijiMovement]) -> SetupPhase {
        guard !movements.isEmpty else {
            return .empty
        }

        let hasInvalidMovement = movements.contains {
            $0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
            $0.duration <= 0 ||
            $0.steps.isEmpty
        }

        if hasInvalidMovement {
            return .error(L10n.tr("common.error.invalid_movement_retry", "Movement information is incomplete. Please reload."))
        }

        return .content
    }

    private func handleStartTap() {
        guard canStartPractice else {
            if !unavailableMovements.isEmpty {
                let names = unavailableMovements.map(\.localizedName).joined(separator: L10n.tr("common.separator.list", ", "))
                startErrorMessage = L10n.f("practice.setup.error.missing_frames", "These movements are missing frame assets: %@.", names)
            } else {
                startErrorMessage = L10n.tr("practice.setup.error.cannot_start", "Current conditions are insufficient to start practice. Please check movement data.")
            }
            return
        }

        if practiceViewModel.state == .running || practiceViewModel.state == .paused {
            showReplaceSessionConfirm = true
            return
        }

        startPractice(forceReplace: false)
    }

    private func startPractice(forceReplace: Bool) {
        if forceReplace {
            practiceViewModel.exitSession()
        }

        practiceViewModel.start(plan: selectedPlan, source: teachingViewModel.movements)

        if practiceViewModel.state == .running {
            showSession = true
        } else {
            startErrorMessage = L10n.tr("practice.setup.error.start_failed", "Failed to start practice. Please try again.")
        }
    }

    @ViewBuilder
    private func stateCard<Action: View>(
        title: String,
        subtitle: String,
        icon: String,
        @ViewBuilder action: () -> Action
    ) -> some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.secondary)

            VStack(spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(TaijiTheme.ink)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            action()
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .taijiCard()
    }
}

private enum SetupPhase: Equatable {
    case loading
    case empty
    case error(String)
    case content
}
