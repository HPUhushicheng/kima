import SwiftUI

@main
struct kimaApp: App {
    @StateObject private var teachingViewModel: TeachingViewModel
    @StateObject private var practiceViewModel: PracticeViewModel
    @StateObject private var streakViewModel: StreakViewModel

    @State private var showSplash = true
    @State private var showFlowPreviewSplash = false
    @State private var showOnboarding = false
    @AppStorage("has_seen_onboarding") private var hasSeenOnboarding = false
    @AppStorage("onboarding_experience_level") private var onboardingExperienceLevel = ""

    init() {
        let recordStore = PracticeRecordStore()
        let repository = MovementRepository()
        _teachingViewModel = StateObject(wrappedValue: TeachingViewModel(repository: repository))
        _practiceViewModel = StateObject(wrappedValue: PracticeViewModel(recordStore: recordStore))
        _streakViewModel = StateObject(wrappedValue: StreakViewModel(recordStore: recordStore))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if showSplash {
                    SplashScreen {
                        handlePrimarySplashFinished()
                    }
                    .transition(.opacity)
                } else if showFlowPreviewSplash {
                    FlowPreviewSplashView {
                        handleFlowPreviewSplashFinished()
                    }
                    .transition(.opacity)
                } else if showOnboarding {
                    OnboardingView(
                        onSkip: finishOnboarding,
                        onComplete: { option in
                            onboardingExperienceLevel = option.id
                            finishOnboarding()
                        }
                    )
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                } else {
                    ContentView()
                        .environmentObject(teachingViewModel)
                        .environmentObject(practiceViewModel)
                        .environmentObject(streakViewModel)
                        .transition(.opacity)
                }
            }
        }
    }

    private func handlePrimarySplashFinished() {
        withAnimation(.easeInOut(duration: 0.35)) {
            showSplash = false
            showFlowPreviewSplash = true
        }
    }

    private func handleFlowPreviewSplashFinished() {
        withAnimation(.easeInOut(duration: 0.35)) {
            showFlowPreviewSplash = false
            showOnboarding = !hasSeenOnboarding
        }
    }

    private func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.32)) {
            hasSeenOnboarding = true
            showOnboarding = false
        }
    }
}
