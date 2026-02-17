import Foundation

protocol PracticeRecordStoring {
    func fetchAll() -> [PracticeRecord]
    func append(_ record: PracticeRecord)
}

final class PracticeRecordStore: PracticeRecordStoring {
    private let key = "taiji_practice_records_v1"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func fetchAll() -> [PracticeRecord] {
        guard let data = defaults.data(forKey: key) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([PracticeRecord].self, from: data)) ?? []
    }

    func append(_ record: PracticeRecord) {
        var records = fetchAll()
        records.append(record)
        save(records)
    }

    private func save(_ records: [PracticeRecord]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(records) else { return }
        defaults.set(data, forKey: key)
    }
}
