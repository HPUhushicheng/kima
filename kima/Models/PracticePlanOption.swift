import Foundation

enum PracticePlanOption: Int, CaseIterable, Identifiable {
    case four = 4
    case eight = 8

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .four:
            return L10n.tr("practice.plan.four", "4 forms")
        case .eight:
            return L10n.tr("practice.plan.eight", "8 forms")
        }
    }
}
