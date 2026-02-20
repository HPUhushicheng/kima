import SwiftUI

struct PracticeResultView: View {
    let result: PracticeResult
    let completedMovements: [TaijiMovement]
    let onDone: () -> Void

    private let frameRepository = PostureFrameRepository.shared

    @State private var showMedal = false

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            ScrollView {
                VStack(spacing: 18) {
                    Image(systemName: "medal.star.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(TaijiTheme.clay)
                        .scaleEffect(showMedal ? 1 : 0.75)
                        .opacity(showMedal ? 1 : 0)

                    Text(L10n.tr("practice.result.title", "Practice Complete"))
                        .font(.largeTitle.weight(.bold))
                        .fontDesign(.serif)
                        .foregroundStyle(TaijiTheme.ink)

                    VStack(spacing: 10) {
                        statRow(
                            title: L10n.tr("practice.result.stat.completed", "Completed Forms"),
                            value: L10n.f("practice.result.stat.completed.value", "%d", result.completedCount)
                        )
                        statRow(
                            title: L10n.tr("practice.result.stat.duration", "Total Duration"),
                            value: L10n.f("practice.result.stat.duration.value", "%d sec", result.totalDuration)
                        )
                        statRow(
                            title: L10n.tr("practice.result.stat.time", "Finished At"),
                            value: Self.timeFormatter.string(from: result.finishedAt)
                        )
                    }
                    .padding(16)
                    .taijiCard()

                    reviewStrip

                    Text(L10n.tr("practice.result.comment", "Rhythm is stable and transitions are smoother. Keep going."))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Button(L10n.tr("practice.result.back", "Back to Practice")) {
                        onDone()
                    }
                    .buttonStyle(.plain)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(TaijiTheme.accentGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: TaijiTheme.jade.opacity(0.3), radius: 12, x: 0, y: 8)
                }
                .padding(24)
            }
        }
        .navigationTitle(L10n.tr("practice.result.nav_title", "Result"))
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.62)) {
                showMedal = true
            }
        }
    }

    private var reviewStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.tr("practice.result.review.title", "Completed Movement Review"))
                .font(.headline)
                .foregroundStyle(TaijiTheme.ink)

            if completedMovements.isEmpty {
                Text(L10n.tr("practice.result.review.empty", "No movement review data."))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(completedMovements) { movement in
                            reviewItem(for: movement)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .taijiCard()
    }

    private func reviewItem(for movement: TaijiMovement) -> some View {
        let frames = frameRepository.frames(for: movement)

        return VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(TaijiTheme.ink.opacity(0.08))

                PostureFramePlayer(
                    frameURLs: frames,
                    mode: .manual(index: .constant(0)),
                    placeholderTitle: L10n.tr("posture.placeholder.none", "No frame")
                )
                .padding(6)

                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(TaijiTheme.jade)
                    .padding(6)
            }
            .frame(width: 120, height: 82)

            Text(movement.localizedName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(TaijiTheme.ink)
                .lineLimit(1)
        }
        .frame(width: 120, alignment: .leading)
    }

    private func statRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(TaijiTheme.ink)
        }
        .padding(.horizontal, 4)
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()
}
