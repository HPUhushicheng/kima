import Foundation

struct PracticeRecord: Identifiable, Codable {
    let id: UUID
    let date: Date
    let totalDuration: Int
    let completedCount: Int
}
