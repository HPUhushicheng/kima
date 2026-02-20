import SwiftUI

struct MovementDetailView: View {
    let movement: TaijiMovement

    private let frameRepository = PostureFrameRepository.shared

    @State private var frameURLs: [URL] = []
    @State private var assetState: PostureAssetState = .missingFolder
    @State private var isPlaying = true
    @State private var manualIndex = 0
    @State private var activeFrameIndex = 0
    @State private var pulse = false

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    playerSection

                    HStack(spacing: 12) {
                        BreathBadge(text: movement.localizedBreathPattern)
                        Text(L10n.f("teaching.detail.suggested_duration", "Suggested duration: %d sec", movement.duration))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text(L10n.tr("teaching.detail.steps", "Movement Steps"))
                            .font(.title3.weight(.bold))
                            .foregroundStyle(TaijiTheme.ink)

                        ForEach(movement.steps.indices, id: \.self) { index in
                            stepRow(index: index, step: movement.localizedStep(at: index))
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(movement.localizedName)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            loadAssets()
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulse.toggle()
            }
        }
    }

    @ViewBuilder
    private var playerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.tr("teaching.detail.demo", "Movement Demo"))
                .font(.title3.weight(.bold))
                .foregroundStyle(TaijiTheme.ink)

            if assetState == .ready, !frameURLs.isEmpty {
                VStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(TaijiTheme.surfaceGradient)

                        Circle()
                            .fill(TaijiTheme.jade.opacity(0.08))
                            .scaleEffect(pulse ? 1.04 : 0.96)

                        PostureFramePlayer(
                            frameURLs: frameURLs,
                            mode: playbackMode,
                            placeholderTitle: L10n.tr("posture.placeholder.detail", "No posture frame")
                        ) { frameIndex in
                            activeFrameIndex = frameIndex
                            if !isPlaying {
                                manualIndex = frameIndex
                            }
                        }
                        .padding(14)
                    }
                    .frame(height: 255)
                    .taijiCard()

                    controls
                    frameDots
                }
            } else {
                fallbackStateCard
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Button {
                    if isPlaying {
                        isPlaying = false
                        manualIndex = activeFrameIndex
                    } else {
                        isPlaying = true
                    }
                } label: {
                    Label(
                        isPlaying ? L10n.tr("common.pause", "Pause") : L10n.tr("common.play", "Play"),
                        systemImage: isPlaying ? "pause.fill" : "play.fill"
                    )
                    .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(TaijiTheme.jade)

                Text(
                    isPlaying
                    ? L10n.tr("teaching.detail.autoplay", "Auto playing")
                    : L10n.tr("teaching.detail.drag_to_seek", "Drag slider to preview")
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            Slider(
                value: Binding(
                    get: { Double(manualIndex + 1) },
                    set: { newValue in
                        isPlaying = false
                        manualIndex = max(0, Int(newValue.rounded()) - 1)
                    }
                ),
                in: 1...Double(max(frameURLs.count, 1)),
                step: 1
            )
            .tint(TaijiTheme.clay)
            .disabled(frameURLs.count <= 1)
        }
    }

    private var frameDots: some View {
        HStack(spacing: 8) {
            ForEach(frameURLs.indices, id: \.self) { index in
                Circle()
                    .fill(index == currentDotIndex ? TaijiTheme.jade : TaijiTheme.ink.opacity(0.2))
                    .frame(width: index == currentDotIndex ? 10 : 7, height: index == currentDotIndex ? 10 : 7)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var currentDotIndex: Int {
        isPlaying ? activeFrameIndex : manualIndex
    }

    private var playbackMode: PostureFramePlaybackMode {
        if isPlaying {
            return .loop(fps: 1.8)
        }
        return .manual(index: $manualIndex)
    }

    private var fallbackStateCard: some View {
        VStack(spacing: 12) {
            Image(systemName: fallbackIcon)
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.secondary)

            Text(fallbackTitle)
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            Text(fallbackSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button(L10n.tr("common.retry_load", "Retry Load")) {
                frameRepository.invalidate(for: movement.pathAssetName)
                loadAssets()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .taijiCard()
    }

    private var fallbackTitle: String {
        switch assetState {
        case .missingFolder:
            return L10n.tr("posture.state.missing_folder.title", "Frame folder not found")
        case .empty:
            return L10n.tr("posture.state.empty.title", "Frame folder is empty")
        case .invalidNaming:
            return L10n.tr("posture.state.invalid_naming.title", "Invalid frame naming")
        case .ready:
            return L10n.tr("posture.state.no_frames.title", "No frame to display")
        }
    }

    private var fallbackSubtitle: String {
        switch assetState {
        case .missingFolder:
            return L10n.f(
                "posture.state.missing_folder.subtitle",
                "Please ensure posture/%@ is bundled in the app.",
                movement.pathAssetName
            )
        case .empty:
            return L10n.tr("posture.state.empty.subtitle", "Folder exists but no usable images were found.")
        case .invalidNaming:
            return L10n.f(
                "posture.state.invalid_naming.subtitle",
                "Use naming like %@_1.png.",
                movement.pathAssetName
            )
        case .ready:
            return L10n.tr("posture.state.no_frames.subtitle", "This movement currently has no playable frames.")
        }
    }

    private var fallbackIcon: String {
        switch assetState {
        case .missingFolder:
            return "folder.badge.questionmark"
        case .empty:
            return "tray"
        case .invalidNaming:
            return "text.badge.xmark"
        case .ready:
            return "figure.mind.and.body"
        }
    }

    private func stepRow(index: Int, step: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(index + 1)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(TaijiTheme.jade, in: Circle())

            Text(step)
                .font(.body)
                .foregroundStyle(TaijiTheme.ink)

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(stepBackground(for: index), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(stepBorder(for: index), lineWidth: highlightedStepIndex == index ? 1.3 : 0)
        )
    }

    private func stepBackground(for index: Int) -> Color {
        if highlightedStepIndex == index {
            return TaijiTheme.jade.opacity(0.12)
        }
        return Color.white.opacity(0.62)
    }

    private func stepBorder(for index: Int) -> Color {
        highlightedStepIndex == index ? TaijiTheme.jade.opacity(0.6) : .clear
    }

    private var highlightedStepIndex: Int? {
        guard !movement.steps.isEmpty, !frameURLs.isEmpty else {
            return nil
        }

        let current = Double(currentDotIndex)
        let frameMax = Double(max(frameURLs.count - 1, 1))
        let stepMax = Double(max(movement.steps.count - 1, 0))
        let mapped = Int(round((current / frameMax) * stepMax))
        return min(max(mapped, 0), movement.steps.count - 1)
    }

    private func loadAssets() {
        frameURLs = frameRepository.frames(for: movement)
        assetState = frameRepository.validation(for: movement)
        manualIndex = min(manualIndex, max(frameURLs.count - 1, 0))
        activeFrameIndex = min(activeFrameIndex, max(frameURLs.count - 1, 0))
        if frameURLs.count <= 1 {
            isPlaying = false
        }
    }
}
