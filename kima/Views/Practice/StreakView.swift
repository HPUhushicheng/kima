import SwiftUI

struct StreakView: View {
    @EnvironmentObject private var viewModel: StreakViewModel
    @EnvironmentObject private var teachingViewModel: TeachingViewModel

    private let frameRepository = PostureFrameRepository.shared

    @State private var phase: StreakPhase = .loading
    @State private var showRecentOnly = false
    @State private var showResetFilterConfirm = false

    private let calendar = Calendar.current

    var body: some View {
        ZStack {
            TaijiAmbientBackground()

            Group {
                switch phase {
                case .loading:
                    loadingView
                case .empty:
                    stateView(
                        title: L10n.tr("streak.state.empty.title", "No check-in records"),
                        subtitle: L10n.tr("streak.state.empty.subtitle", "Complete one practice and records will be generated automatically."),
                        icon: "calendar.badge.exclamationmark"
                    ) {
                        Button(L10n.tr("common.refresh", "Refresh")) {
                            refresh()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                case .error(let message):
                    stateView(
                        title: L10n.tr("streak.state.error.title", "Record data error"),
                        subtitle: message,
                        icon: "exclamationmark.triangle"
                    ) {
                        Button(L10n.tr("common.retry", "Retry")) {
                            refresh()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                case .content:
                    contentList
                }
            }
        }
        .navigationTitle(L10n.tr("streak.nav_title", "Check-in"))
        .task {
            guard case .loading = phase else { return }
            refresh()
        }
        .refreshable {
            refresh()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(
                        showRecentOnly
                        ? L10n.tr("streak.menu.show_all", "Show all records")
                        : L10n.tr("streak.menu.last_7", "Last 7 days only")
                    ) {
                        showRecentOnly.toggle()
                    }

                    if showRecentOnly {
                        Button(L10n.tr("streak.menu.reset_filter", "Reset filter"), role: .destructive) {
                            showResetFilterConfirm = true
                        }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
            }
        }
        .alert(L10n.tr("streak.alert.reset.title", "Reset filter"), isPresented: $showResetFilterConfirm) {
            Button(L10n.tr("common.cancel", "Cancel"), role: .cancel) {}
            Button(L10n.tr("common.reset", "Reset"), role: .destructive) {
                showRecentOnly = false
            }
        } message: {
            Text(L10n.tr("streak.alert.reset.message", "This will restore full history display."))
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text(L10n.tr("streak.loading", "Loading check-in records..."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var contentList: some View {
        ScrollView {
            VStack(spacing: 14) {
                summaryCard

                if filteredRecords.isEmpty {
                    Text(L10n.tr("streak.filtered_empty", "No records under current filter."))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .taijiCard()
                } else {
                    ForEach(filteredRecords) { record in
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(Self.dateFormatter.string(from: record.date))
                                    .font(.headline)
                                    .foregroundStyle(TaijiTheme.ink)
                                Text(
                                    L10n.f(
                                        "streak.record.meta",
                                        "Forms %d · %d sec",
                                        record.completedCount,
                                        record.totalDuration
                                    )
                                )
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(TaijiTheme.jade)
                        }
                        .padding(16)
                        .taijiCard()
                    }
                }
            }
            .padding(20)
        }
    }

    private var summaryCard: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.f("streak.summary.current", "Current streak %d days", viewModel.currentStreak))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(TaijiTheme.ink)

                Text(
                    L10n.f(
                        "streak.summary.today",
                        "Today: %@",
                        viewModel.todayDone
                        ? L10n.tr("common.status.completed", "Completed")
                        : L10n.tr("common.status.not_completed", "Not completed")
                    )
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)

                Text(
                    L10n.f(
                        "streak.summary.total",
                        "Total practice: %d · %d sec",
                        viewModel.records.count,
                        totalDuration
                    )
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            Spacer()

            latestThumbnail
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .taijiCard()
    }

    private var latestThumbnail: some View {
        Group {
            if let movement = teachingViewModel.movements.first {
                let frames = frameRepository.frames(for: movement)
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(TaijiTheme.ink.opacity(0.08))

                    PostureFramePlayer(
                        frameURLs: frames,
                        mode: .manual(index: .constant(0)),
                        placeholderTitle: L10n.tr("posture.placeholder.thumbnail", "No thumbnail")
                    )
                    .padding(5)

                    Text(L10n.tr("streak.latest", "Latest"))
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(TaijiTheme.jade.opacity(0.82), in: Capsule())
                        .foregroundStyle(.white)
                        .padding(6)
                }
                .frame(width: 110, height: 84)
            } else {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(TaijiTheme.ink.opacity(0.08))
                    .frame(width: 110, height: 84)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    }
            }
        }
    }

    private var filteredRecords: [PracticeRecord] {
        guard showRecentOnly else {
            return viewModel.records
        }

        guard let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: Date()) else {
            return viewModel.records
        }

        return viewModel.records.filter { $0.date >= sevenDaysAgo }
    }

    private var totalDuration: Int {
        filteredRecords.reduce(0) { $0 + max(0, $1.totalDuration) }
    }

    private func refresh() {
        phase = .loading
        teachingViewModel.reload()
        viewModel.reload()
        phase = resolvePhase(records: viewModel.records)
    }

    private func resolvePhase(records: [PracticeRecord]) -> StreakPhase {
        guard !records.isEmpty else {
            return .empty
        }

        let hasInvalidRecord = records.contains { $0.completedCount < 0 || $0.totalDuration < 0 }
        if hasInvalidRecord {
            return .error(L10n.tr("streak.error.invalid_record", "Negative duration or count found. Check record source."))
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

            Text(title)
                .font(.headline)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            action()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

private enum StreakPhase {
    case loading
    case empty
    case error(String)
    case content
}
