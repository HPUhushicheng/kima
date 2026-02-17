import SwiftUI

@main
struct kimaApp: App {
    @StateObject private var teachingViewModel: TeachingViewModel
    @StateObject private var practiceViewModel: PracticeViewModel
    @StateObject private var streakViewModel: StreakViewModel

    init() {
        let recordStore = PracticeRecordStore()
        let repository = MovementRepository()
        _teachingViewModel = StateObject(wrappedValue: TeachingViewModel(repository: repository))
        _practiceViewModel = StateObject(wrappedValue: PracticeViewModel(recordStore: recordStore))
        _streakViewModel = StateObject(wrappedValue: StreakViewModel(recordStore: recordStore))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(teachingViewModel)
                .environmentObject(practiceViewModel)
                .environmentObject(streakViewModel)
        }
    }
}
