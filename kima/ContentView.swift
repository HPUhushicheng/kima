import SwiftUI

struct ContentView: View {
    var body: some View {
        RootTabView()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(TeachingViewModel(repository: MovementRepository()))
            .environmentObject(PracticeViewModel(recordStore: PracticeRecordStore()))
            .environmentObject(StreakViewModel(recordStore: PracticeRecordStore()))
    }
}
