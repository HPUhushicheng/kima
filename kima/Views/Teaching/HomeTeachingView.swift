import SwiftUI

struct HomeTeachingView: View {
    @EnvironmentObject private var viewModel: TeachingViewModel
    @EnvironmentObject private var streakViewModel: StreakViewModel

    private let frameRepository = PostureFrameRepository.shared

    @State private var phase: LoadingPhase = .loading
    @State private var drawnMovement: TaijiMovement?
    @State private var drawCardRotation: Double = 0
    @State private var isDrawingCard = false

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            Group {
                switch phase {
                case .loading:
                    loadingView
                case .empty:
                    stateView(
                        title: L10n.tr("teaching.home.state.empty.title", "No teaching movements yet"),
                        subtitle: L10n.tr("teaching.home.state.empty.subtitle", "Pull to refresh or try again later."),
                        icon: "tray"
                    ) {
                        Button(L10n.tr("common.reload", "Reload")) {
                            refresh()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                case .error(let message):
                    stateView(
                        title: L10n.tr("teaching.home.state.error.title", "Movement data error"),
                        subtitle: message,
                        icon: "exclamationmark.triangle"
                    ) {
                        Button(L10n.tr("common.retry", "Retry")) {
                            refresh()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                case .content:
                    contentView
                }
            }
        }
        .navigationTitle(L10n.tr("teaching.home.title", "Tai Chi Learning"))
        .navigationDestination(for: TaijiMovement.self) { movement in
            MovementDetailView(movement: movement)
        }
        .task {
            guard case .loading = phase else { return }
            refresh()
        }
        .refreshable {
            refresh()
        }
    }

    private var contentView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                heroCard
                drawCardSection

                Text(L10n.tr("teaching.home.list.title", "Movement List"))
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

    private var loadingView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                heroCard
                    .redacted(reason: .placeholder)

                drawCardSkeleton

                Text(L10n.tr("teaching.home.list.title", "Movement List"))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(TaijiTheme.ink)

                ForEach(0..<4, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(TaijiTheme.surfaceGradient)
                        .frame(height: 112)
                        .overlay(alignment: .leading) {
                            ProgressView()
                                .padding(.leading, 20)
                        }
                }
            }
            .padding(20)
            .padding(.bottom, 16)
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.tr("teaching.home.hero.title", "Today's Teaching"))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(TaijiTheme.ink)

                    Text(todayText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(L10n.f("teaching.home.hero.forms", "%d forms", viewModel.movements.count))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(TaijiTheme.clay)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.65), in: Capsule())
            }

            Text(L10n.tr("teaching.home.hero.subtitle", "Learn movement paths like flipping cards. Start with the form you draw."))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                heroStatChip(title: L10n.tr("streak.current.title", "Streak"), value: L10n.f("common.days.count", "%d days", streakViewModel.currentStreak))
                heroStatChip(title: L10n.tr("common.today", "Today"), value: streakViewModel.todayDone ? L10n.tr("common.status.done", "Done") : L10n.tr("common.status.not_done", "Not Done"))
            }
        }
        .padding(18)
        .taijiCard()
    }

    private var drawCardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(L10n.tr("teaching.home.draw.title", "Draw and Learn"))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(TaijiTheme.ink)

                Spacer()

                if let movement = displayedMovement {
                    Text(L10n.f("teaching.home.draw.order", "Form %d", movementOrder(for: movement)))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(TaijiTheme.jade)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(TaijiTheme.jade.opacity(0.12), in: Capsule())
                }
            }

            ZStack {
                deckBackCard(opacity: 0.30, verticalOffset: 18)
                deckBackCard(opacity: 0.45, verticalOffset: 9)

                drawFeaturedCard
                    .rotation3DEffect(
                        .degrees(drawCardRotation),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 0.72
                    )
            }
            .padding(.top, 6)
        }
    }

    private var drawFeaturedCard: some View {
        Group {
            if let movement = displayedMovement {
                drawCardContent(for: movement)
            } else {
                drawCardEmptyState
            }
        }
        .frame(height: 446)
    }

    private func drawCardContent(for movement: TaijiMovement) -> some View {
        let frameURLs = frameRepository.frames(for: movement)
        let validation = frameRepository.validation(for: movement)

        return VStack(spacing: 14) {
            HStack(alignment: .top) {
                Text(orderLabel(for: movement))
                    .font(.system(size: 68, weight: .semibold, design: .serif))
                    .foregroundStyle(TaijiTheme.ink.opacity(0.13))
                    .lineLimit(1)

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(L10n.tr("common.skill_level", "Skill Level"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("L\(movement.level)")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(TaijiTheme.ink)
                }
            }

            ZStack {
                Circle()
                    .fill(Color.white)
                    .shadow(color: TaijiTheme.ink.opacity(0.10), radius: 18, x: 0, y: 12)

                Circle()
                    .stroke(TaijiTheme.ink.opacity(0.12), lineWidth: 2)

                PostureFramePlayer(
                    frameURLs: frameURLs,
                    mode: .loop(fps: 1.9),
                    placeholderTitle: L10n.tr("posture.placeholder.short", "No frame")
                )
                .clipShape(Circle())
                .padding(16)
            }
            .frame(width: 230, height: 230)

            Text(movement.localizedName)
                .font(.title3.weight(.semibold))
                .foregroundStyle(TaijiTheme.ink)
                .lineLimit(1)

            Text(L10n.f("teaching.home.draw.meta", "%d sec training · %d steps", movement.duration, movement.steps.count))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if validation != .ready {
                Text(L10n.tr("teaching.home.draw.frame_fallback", "Frames are incomplete. The app will fallback to text steps."))
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            HStack(spacing: 8) {
                Button {
                    drawRandomMovement()
                } label: {
                    drawActionLabel(
                        title: isDrawingCard ? L10n.tr("teaching.home.draw.drawing", "Drawing") : L10n.tr("teaching.home.draw.shuffle", "Shuffle"),
                        icon: isDrawingCard ? "hourglass" : "shuffle",
                        emphasized: false
                    )
                }
                .buttonStyle(.plain)
                .disabled(isDrawingCard || viewModel.movements.count <= 1)
                .opacity(isDrawingCard || viewModel.movements.count <= 1 ? 0.55 : 1)

                NavigationLink(value: movement) {
                    drawActionLabel(title: L10n.tr("common.detail", "Details"), icon: "book", emphasized: false)
                }
                .buttonStyle(.plain)

                NavigationLink(value: movement) {
                    drawActionLabel(title: L10n.tr("common.start_learning", "Start"), icon: "play.fill", emphasized: true)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 14)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.94), TaijiTheme.mist.opacity(0.58)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.88), lineWidth: 1)
        )
        .shadow(color: TaijiTheme.ink.opacity(0.12), radius: 20, x: 0, y: 12)
    }

    private var drawCardEmptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(TaijiTheme.jade)

            Text(L10n.tr("teaching.home.draw.waiting", "Waiting for available movements"))
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            Text(L10n.tr("teaching.home.draw.waiting.subtitle", "Load movement data before drawing a card."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.90), TaijiTheme.mist.opacity(0.62)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.88), lineWidth: 1)
        )
    }

    private func deckBackCard(opacity: Double, verticalOffset: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(Color.white.opacity(opacity))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.white.opacity(0.65), lineWidth: 1)
            )
            .frame(height: 446)
            .offset(y: verticalOffset)
            .padding(.horizontal, 12)
    }

    private func drawActionLabel(title: String, icon: String, emphasized: Bool) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
            Text(title)
                .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(emphasized ? TaijiTheme.clay : TaijiTheme.ink)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.86), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(emphasized ? TaijiTheme.clay.opacity(0.65) : Color.white.opacity(0.75), lineWidth: 1)
        )
    }

    private var drawCardSkeleton: some View {
        VStack(alignment: .leading, spacing: 12) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.55))
                .frame(width: 120, height: 20)

            ZStack {
                deckBackCard(opacity: 0.30, verticalOffset: 18)
                deckBackCard(opacity: 0.45, verticalOffset: 9)

                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(TaijiTheme.surfaceGradient)
                    .frame(height: 446)
                    .overlay {
                        ProgressView()
                    }
            }
            .frame(height: 470)
        }
        .redacted(reason: .placeholder)
    }

    private func heroStatChip(title: String, value: String) -> some View {
        HStack(spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(TaijiTheme.ink)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.white.opacity(0.65), in: Capsule())
    }

    private func movementCard(_ movement: TaijiMovement) -> some View {
        let validation = frameRepository.validation(for: movement)
        let frameURLs = frameRepository.frames(for: movement)

        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(TaijiTheme.ink.opacity(0.08))

                PostureFramePlayer(
                    frameURLs: frameURLs,
                    mode: .loop(fps: 1.8),
                    placeholderTitle: L10n.tr("posture.placeholder.short", "No frame")
                )
                .padding(6)
            }
            .frame(width: 110, height: 76)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(movement.localizedName)
                        .font(.headline)
                        .foregroundStyle(TaijiTheme.ink)

                    if validation != .ready {
                        Text(L10n.tr("posture.placeholder.short", "No frame"))
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.orange.opacity(0.14), in: Capsule())
                    }
                }

                Text(L10n.f("teaching.home.list.meta", "Level L%d · Suggested %d sec", movement.level, movement.duration))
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

    private var displayedMovement: TaijiMovement? {
        guard !viewModel.movements.isEmpty else { return nil }

        if let drawnMovement,
           viewModel.movements.contains(where: { $0.id == drawnMovement.id }) {
            return drawnMovement
        }

        return viewModel.movements.first
    }

    private func drawRandomMovement() {
        guard !isDrawingCard else { return }
        guard let picked = pickMovementForDraw() else { return }

        isDrawingCard = true

        withAnimation(.easeIn(duration: 0.14)) {
            drawCardRotation = -88
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            drawnMovement = picked

            withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                drawCardRotation = 0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                isDrawingCard = false
            }
        }
    }

    private func pickMovementForDraw() -> TaijiMovement? {
        guard !viewModel.movements.isEmpty else { return nil }

        guard let current = displayedMovement,
              viewModel.movements.count > 1 else {
            return viewModel.movements.randomElement()
        }

        let candidates = viewModel.movements.filter { $0.id != current.id }
        return candidates.randomElement() ?? viewModel.movements.randomElement()
    }

    private func movementOrder(for movement: TaijiMovement) -> Int {
        guard let index = viewModel.movements.firstIndex(where: { $0.id == movement.id }) else {
            return 1
        }

        return index + 1
    }

    private func orderLabel(for movement: TaijiMovement) -> String {
        String(format: "%02d", movementOrder(for: movement))
    }

    private var todayText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.setLocalizedDateFormatFromTemplate("MMM d EEEE")
        return formatter.string(from: Date())
    }

    private func refresh() {
        phase = .loading
        viewModel.reload()
        streakViewModel.reload()

        if let drawnMovement,
           !viewModel.movements.contains(where: { $0.id == drawnMovement.id }) {
            self.drawnMovement = nil
        }

        isDrawingCard = false
        drawCardRotation = 0
        phase = resolvePhase(for: viewModel.movements)
    }

    private func resolvePhase(for movements: [TaijiMovement]) -> LoadingPhase {
        guard !movements.isEmpty else {
            return .empty
        }

        let hasInvalidMovement = movements.contains {
            $0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
            $0.duration <= 0 ||
            $0.steps.isEmpty
        }

        if hasInvalidMovement {
            return .error(L10n.tr("common.error.invalid_movement", "Movement info is incomplete. Please check data source."))
        }

        return .content
    }

    @ViewBuilder
    private func stateView<Action: View>(
        title: String,
        subtitle: String,
        icon: String,
        @ViewBuilder action: () -> Action
    ) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30, weight: .semibold))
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
        .padding(24)
        .taijiCard()
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private enum LoadingPhase: Equatable {
    case loading
    case empty
    case error(String)
    case content
}
