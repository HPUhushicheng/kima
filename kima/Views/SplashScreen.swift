import SwiftUI

struct SplashScreen: View {
    let onFinished: () -> Void

    @State private var didStart = false
    @State private var isExiting = false
    @State private var flowPhase = false
    @State private var logoBreath = false

    @State private var markOpacity = 0.0
    @State private var markScale: CGFloat = 0.36
    @State private var outerTrimStart: CGFloat = 0.92
    @State private var outerTrimEnd: CGFloat = 0.92
    @State private var waveTrimStart: CGFloat = 0.86
    @State private var waveTrimEnd: CGFloat = 0.86

    @State private var titleOpacity = 0.0
    @State private var titleOffset: CGFloat = 14

    private let totalDuration: TimeInterval = 2.75
    private let fadeOutDuration: TimeInterval = 0.36

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.96, green: 0.965, blue: 0.972),
                    Color(red: 0.95, green: 0.95, blue: 0.962),
                    Color(red: 0.875, green: 0.86, blue: 0.982)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Color(red: 0.68, green: 0.61, blue: 1.00).opacity(flowPhase ? 0.52 : 0.34),
                    Color(red: 0.79, green: 0.72, blue: 1.00).opacity(flowPhase ? 0.30 : 0.20),
                    .clear
                ],
                center: .center,
                startRadius: 20,
                endRadius: 370
            )
            .frame(width: 500, height: 500)
            .offset(x: flowPhase ? 74 : -40, y: flowPhase ? 560 : 610)
            .blur(radius: flowPhase ? 10 : 18)

            RadialGradient(
                colors: [
                    Color(red: 0.73, green: 0.80, blue: 1.00).opacity(flowPhase ? 0.26 : 0.16),
                    .clear
                ],
                center: .center,
                startRadius: 10,
                endRadius: 300
            )
            .frame(width: 430, height: 430)
            .offset(x: flowPhase ? -110 : 72, y: flowPhase ? 520 : 590)
            .blur(radius: 22)

            LinearGradient(
                colors: [
                    Color.clear,
                    Color(red: 0.86, green: 0.83, blue: 1.00).opacity(0.22),
                    Color(red: 0.64, green: 0.58, blue: 0.98).opacity(flowPhase ? 0.26 : 0.18)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

            VStack(spacing: 30) {
                SplashCircleMark(
                    outerTrimStart: outerTrimStart,
                    outerTrimEnd: outerTrimEnd,
                    waveTrimStart: waveTrimStart,
                    waveTrimEnd: waveTrimEnd
                )
                .frame(width: 74, height: 74)
                .opacity(markOpacity)
                .scaleEffect(markScale * (logoBreath ? 1.03 : 0.98))

                Text("Kima")
                    .font(.system(size: 58, weight: .semibold, design: .rounded))
                    .tracking(2.5)
                    .foregroundStyle(Color(red: 0.36, green: 0.37, blue: 0.41))
                    .opacity(titleOpacity)
                    .offset(y: titleOffset)
            }
            .offset(y: 84)
            .padding(.horizontal, 24)
        }
        .opacity(isExiting ? 0 : 1)
        .statusBarHidden(true)
        .onAppear {
            startIfNeeded()
        }
    }

    private func startIfNeeded() {
        guard !didStart else { return }
        didStart = true

        withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
            flowPhase = true
        }

        withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
            logoBreath = true
        }

        withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
            markOpacity = 1
            markScale = 0.56
            outerTrimEnd = 0.95
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.easeOut(duration: 0.34)) {
                outerTrimStart = 0.76
                outerTrimEnd = 1.0
                markScale = 0.92
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
            withAnimation(.easeOut(duration: 0.30)) {
                outerTrimStart = 0.0
                outerTrimEnd = 1.0
                markScale = 1.0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.36) {
            withAnimation(.easeOut(duration: 0.24)) {
                waveTrimStart = 0.60
                waveTrimEnd = 0.86
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.58) {
            withAnimation(.easeOut(duration: 0.28)) {
                waveTrimStart = 0.0
                waveTrimEnd = 1.0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.easeOut(duration: 0.42)) {
                titleOpacity = 1
                titleOffset = 0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration) {
            finishSplash()
        }
    }

    private func finishSplash() {
        guard !isExiting else { return }

        withAnimation(.easeInOut(duration: fadeOutDuration)) {
            isExiting = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + fadeOutDuration) {
            onFinished()
        }
    }
}

private struct SplashCircleMark: View {
    let outerTrimStart: CGFloat
    let outerTrimEnd: CGFloat
    let waveTrimStart: CGFloat
    let waveTrimEnd: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .trim(from: outerTrimStart, to: outerTrimEnd)
                .stroke(
                    Color(red: 0.11, green: 0.12, blue: 0.14),
                    style: StrokeStyle(lineWidth: 2.7, lineCap: .round)
                )
                .padding(2.4)

            SplashWaveShape()
                .trim(from: waveTrimStart, to: waveTrimEnd)
                .stroke(
                    Color(red: 0.11, green: 0.12, blue: 0.14),
                    style: StrokeStyle(lineWidth: 2.7, lineCap: .round, lineJoin: .round)
                )
                .padding(2.4)
        }
        .shadow(color: Color.black.opacity(0.08), radius: 1.5, x: 0, y: 0.8)
        .drawingGroup(opaque: false, colorMode: .linear)
    }
}

private struct SplashWaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        path.move(to: CGPoint(x: 0.17 * w, y: 0.63 * h))
        path.addCurve(
            to: CGPoint(x: 0.49 * w, y: 0.63 * h),
            control1: CGPoint(x: 0.26 * w, y: 0.48 * h),
            control2: CGPoint(x: 0.37 * w, y: 0.74 * h)
        )
        path.addCurve(
            to: CGPoint(x: 0.73 * w, y: 0.46 * h),
            control1: CGPoint(x: 0.59 * w, y: 0.54 * h),
            control2: CGPoint(x: 0.66 * w, y: 0.46 * h)
        )
        return path
    }
}

struct SplashScreen_Previews: PreviewProvider {
    static var previews: some View {
        SplashScreen(onFinished: {})
    }
}
