import Foundation
import Combine

final class StreakViewModel: ObservableObject {
    @Published private(set) var records: [PracticeRecord] = []

    private let recordStore: PracticeRecordStoring
    private let calendar: Calendar

    init(recordStore: PracticeRecordStoring, calendar: Calendar = .current) {
        self.recordStore = recordStore
        self.calendar = calendar
        reload()
    }

    func reload() {
        records = recordStore.fetchAll().sorted { $0.date > $1.date }
    }

    var todayDone: Bool {
        records.contains { calendar.isDateInToday($0.date) }
    }

    var currentStreak: Int {
        let uniqueDays = uniqueRecordDays()
        guard let firstDay = uniqueDays.first, calendar.isDateInToday(firstDay) else { return 0 }

        var streak = 1
        var previous = firstDay

        for day in uniqueDays.dropFirst() {
            let diff = calendar.dateComponents([.day], from: day, to: previous).day ?? 0
            if diff == 1 {
                streak += 1
                previous = day
            } else {
                break
            }
        }

        return streak
    }

    private func uniqueRecordDays() -> [Date] {
        var seen: Set<Date> = []
        var days: [Date] = []

        for record in records {
            let start = calendar.startOfDay(for: record.date)
            if seen.insert(start).inserted {
                days.append(start)
            }
        }

        return days.sorted(by: >)
    }
}
