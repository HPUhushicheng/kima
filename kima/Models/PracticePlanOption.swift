import Foundation

enum PracticePlanOption: Int, CaseIterable, Identifiable {
    case four = 4
    case eight = 8

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .four:
            return "4 式"
        case .eight:
            return "8 式"
        }
    }
}
