import SwiftUI
import Combine

struct OnboardingView: View {
    let onSkip: () -> Void
    let onComplete: (OnboardingExperienceOption) -> Void

    @State private var selectedOption: OnboardingExperienceOption?
    @State private var animateIn = false
    @State private var flowGlow = false
    @State private var iconIndex = 0

    private let iconTimer = Timer.publish(every: 0.4, on: .main, in: .common).autoconnect()
    private let iconGlyphs = ["∿", "⌣", "◡", "⟲"]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                backgroundLayer

                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Button(action: onSkip) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color(red: 0.21, green: 0.21, blue: 0.24))
                                .frame(width: 38, height: 38)
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                    .padding(.bottom, 8)

                    questionCard
                        .opacity(animateIn ? 1 : 0)
                        .offset(x: animateIn ? 0 : -42)
                        .animation(.spring(response: 0.52, dampingFraction: 0.9).delay(0.06), value: animateIn)

                    VStack(spacing: 10) {
                        ForEach(Array(OnboardingExperienceOption.allCases.enumerated()), id: \.element.id) { index, option in
                            optionButton(option: option)
                                .opacity(animateIn ? 1 : 0)
                                .offset(x: animateIn ? 0 : -38)
                                .animation(.spring(response: 0.56, dampingFraction: 0.92).delay(0.14 + (Double(index) * 0.06)), value: animateIn)
                        }
                    }

                    Spacer(minLength: 0)

                    if let selectedOption {
                        Button {
                            onComplete(selectedOption)
                        } label: {
                            Text(L10n.tr("onboarding.start", "Start with Kima"))
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color(red: 0.54, green: 0.46, blue: 0.95),
                                                    Color(red: 0.72, green: 0.58, blue: 0.97)
                                                ],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                        .padding(.bottom, max(proxy.safeAreaInsets.bottom + 6, 16))
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, proxy.safeAreaInsets.top + 12)
            }
            .ignoresSafeArea()
        }
        .onAppear {
            guard !animateIn else { return }
            animateIn = true

            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                flowGlow = true
            }
        }
        .onReceive(iconTimer) { _ in
            withAnimation(.easeInOut(duration: 0.24)) {
                iconIndex = (iconIndex + 1) % iconGlyphs.count
            }
        }
    }

    private var questionCard: some View {
        HStack(alignment: .center, spacing: -12) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.92))
                Circle()
                    .stroke(Color.white.opacity(0.9), lineWidth: 1.2)
                Text(iconGlyphs[iconIndex])
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(Color(red: 0.38, green: 0.33, blue: 0.59))
            }
            .frame(width: 56, height: 56)
            .shadow(color: Color(red: 0.54, green: 0.48, blue: 0.9).opacity(0.16), radius: 12, x: 0, y: 5)
            .zIndex(1)

            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.tr("onboarding.question.title", "What is your Tai Chi experience?"))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color(red: 0.22, green: 0.22, blue: 0.24))

                Text(L10n.tr("onboarding.question.subtitle", "We will recommend a learning pace that fits your level."))
                    .font(.system(size: 12.5, weight: .regular))
                    .foregroundStyle(Color(red: 0.35, green: 0.35, blue: 0.39))
                    .lineSpacing(2)
            }
            .padding(.vertical, 14)
            .padding(.leading, 18)
            .padding(.trailing, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.58))
            )
        }
    }

    private func optionButton(option: OnboardingExperienceOption) -> some View {
        let isSelected = selectedOption == option

        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                selectedOption = option
            }
        } label: {
            HStack {
                Text(option.title)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(Color(red: 0.23, green: 0.23, blue: 0.26))
                Spacer()
            }
            .padding(.horizontal, 22)
            .frame(height: 64)
            .frame(maxWidth: .infinity)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.68))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        isSelected ? Color(red: 0.96, green: 0.54, blue: 0.77) : .clear,
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var backgroundLayer: some View {
        ZStack {
            Color(red: 0.95, green: 0.95, blue: 0.97)

            RadialGradient(
                colors: [
                    Color(red: 0.84, green: 0.76, blue: 0.97).opacity(flowGlow ? 0.4 : 0.22),
                    .clear
                ],
                center: .center,
                startRadius: 18,
                endRadius: 220
            )
            .frame(width: 260, height: 260)
            .offset(x: flowGlow ? -116 : -86, y: flowGlow ? -230 : -180)
            .blur(radius: 12)

            RadialGradient(
                colors: [
                    Color(red: 0.81, green: 0.83, blue: 0.98).opacity(flowGlow ? 0.34 : 0.18),
                    .clear
                ],
                center: .center,
                startRadius: 22,
                endRadius: 260
            )
            .frame(width: 300, height: 300)
            .offset(x: flowGlow ? 180 : 130, y: flowGlow ? 160 : 210)
            .blur(radius: 20)

            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.98, blue: 0.99).opacity(0.15),
                    Color(red: 0.88, green: 0.84, blue: 0.98).opacity(0.22)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
}

enum OnboardingExperienceOption: String, CaseIterable, Identifiable {
    case beginner
    case month1
    case month6
    case year1
    case longTerm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beginner:
            return L10n.tr("onboarding.option.beginner", "Just started")
        case .month1:
            return L10n.tr("onboarding.option.month1", "Less than 1 month")
        case .month6:
            return L10n.tr("onboarding.option.month6", "1 - 6 months")
        case .year1:
            return L10n.tr("onboarding.option.year1", "6 - 12 months")
        case .longTerm:
            return L10n.tr("onboarding.option.long_term", "Long-term practice")
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(onSkip: {}, onComplete: { _ in })
    }
}
