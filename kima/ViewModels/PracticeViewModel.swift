import Foundation
import Combine

enum PracticeState: Equatable {
    case idle
    case running
    case paused
    case completed
}

final class PracticeViewModel: ObservableObject {
    @Published private(set) var state: PracticeState = .idle
    @Published private(set) var queue: [TaijiMovement] = []
    @Published private(set) var currentIndex = 0
    @Published private(set) var remainingSeconds = 0
    @Published private(set) var elapsedSeconds = 0
    @Published private(set) var lastResult: PracticeResult?

    private let recordStore: PracticeRecordStoring
    private var timer: Timer?

    init(recordStore: PracticeRecordStoring) {
        self.recordStore = recordStore
    }

    deinit {
        stopTimer()
    }

    var currentMovement: TaijiMovement? {
        guard queue.indices.contains(currentIndex) else { return nil }
        return queue[currentIndex]
    }

    var progressText: String {
        guard !queue.isEmpty else { return "0/0" }
        return "\(min(currentIndex + 1, queue.count))/\(queue.count)"
    }

    var movementProgress: Double {
        let total = max(currentMovement?.duration ?? 0, 1)
        let elapsed = max(total - remainingSeconds, 0)
        return min(max(Double(elapsed) / Double(total), 0), 1)
    }

    var totalProgress: Double {
        guard !queue.isEmpty else { return 0 }
        let completed = Double(currentIndex)
        let active = state == .completed ? 1.0 : movementProgress
        return min((completed + active) / Double(queue.count), 1)
    }

    func start(plan: PracticePlanOption, source: [TaijiMovement]) {
        stopTimer()
        let count = min(plan.rawValue, source.count)
        queue = Array(source.prefix(count))
        currentIndex = 0
        elapsedSeconds = 0
        lastResult = nil

        guard let first = queue.first else {
            state = .idle
            return
        }

        remainingSeconds = first.duration
        state = .running
        startTimer()
    }

    func pause() {
        guard state == .running else { return }
        state = .paused
        stopTimer()
    }

    func resume() {
        guard state == .paused else { return }
        state = .running
        startTimer()
    }

    func exitSession() {
        stopTimer()
        queue = []
        currentIndex = 0
        remainingSeconds = 0
        elapsedSeconds = 0
        state = .idle
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard state == .running else { return }
        guard !queue.isEmpty else {
            completeSession()
            return
        }

        elapsedSeconds += 1

        if remainingSeconds > 1 {
            remainingSeconds -= 1
            return
        }

        advance()
    }

    private func advance() {
        let nextIndex = currentIndex + 1
        guard queue.indices.contains(nextIndex) else {
            completeSession()
            return
        }

        currentIndex = nextIndex
        remainingSeconds = queue[nextIndex].duration
    }

    private func completeSession() {
        stopTimer()

        let result = PracticeResult(
            completedCount: queue.count,
            totalDuration: elapsedSeconds,
            finishedAt: Date()
        )
        lastResult = result
        state = .completed

        recordStore.append(
            PracticeRecord(
                id: UUID(),
                date: result.finishedAt,
                totalDuration: result.totalDuration,
                completedCount: result.completedCount
            )
        )
    }
}
