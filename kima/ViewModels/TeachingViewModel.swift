import Foundation
import Combine

final class TeachingViewModel: ObservableObject {
    @Published private(set) var movements: [TaijiMovement] = []
    private let repository: MovementRepository

    init(repository: MovementRepository) {
        self.repository = repository
        reload()
    }

    func reload() {
        movements = repository.loadMovements()
    }
}
