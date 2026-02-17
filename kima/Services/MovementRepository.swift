import Foundation

final class MovementRepository {
    func loadMovements() -> [TaijiMovement] {
        guard
            let url = Bundle.main.url(forResource: "movements", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let movements = try? JSONDecoder().decode([TaijiMovement].self, from: data),
            !movements.isEmpty
        else {
            return TaijiMovement.sample
        }

        return movements
    }
}
