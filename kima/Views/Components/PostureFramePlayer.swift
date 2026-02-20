import SwiftUI
import UIKit

enum PostureFramePlaybackMode {
    case loop(fps: Double)
    case synced(progress: Double)
    case manual(index: Binding<Int>)
}

struct PostureFramePlayer: View {
    let frameURLs: [URL]
    let mode: PostureFramePlaybackMode
    var placeholderTitle: String = L10n.tr("posture.placeholder.default", "No frame available")
    var onFrameChange: ((Int) -> Void)? = nil

    @State private var renderedIndex = 0

    private var frameCount: Int {
        frameURLs.count
    }

    var body: some View {
        ZStack {
            if frameURLs.isEmpty {
                placeholder
            } else if let image = imageForCurrentFrame() {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .id(renderedIndex)
            } else {
                placeholder
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .animation(.easeOut(duration: 0.18), value: renderedIndex)
        .task(id: loopTaskKey) {
            guard case .loop(let fps) = mode, frameCount > 1 else {
                return
            }

            let interval = UInt64((1.0 / max(fps, 0.1)) * 1_000_000_000)
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: interval)
                await MainActor.run {
                    advanceLoopFrame()
                }
            }
        }
        .onAppear {
            syncFrameFromMode()
            onFrameChange?(renderedIndex)
        }
        .onChange(of: syncedProgressValue) { _, _ in
            syncFrameFromMode()
        }
        .onChange(of: manualIndexValue) { _, _ in
            syncFrameFromMode()
        }
        .onChange(of: frameCount) { _, _ in
            renderedIndex = clamp(renderedIndex)
        }
        .onChange(of: renderedIndex) { _, newValue in
            onFrameChange?(newValue)
        }
    }

    private var placeholder: some View {
        VStack(spacing: 8) {
            Image(systemName: "figure.mind.and.body")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(placeholderTitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(12)
    }

    private var syncedProgressValue: Double? {
        guard case .synced(let progress) = mode else {
            return nil
        }
        return progress
    }

    private var manualIndexValue: Int? {
        guard case .manual(let binding) = mode else {
            return nil
        }
        return binding.wrappedValue
    }

    private var loopTaskKey: String {
        guard case .loop(let fps) = mode else {
            return "no-loop-\(frameCount)"
        }
        return "loop-\(frameCount)-\(fps)"
    }

    private func syncFrameFromMode() {
        guard frameCount > 0 else {
            renderedIndex = 0
            return
        }

        switch mode {
        case .loop:
            renderedIndex = clamp(renderedIndex)
        case .synced(let progress):
            renderedIndex = index(for: progress)
        case .manual(let binding):
            renderedIndex = clamp(binding.wrappedValue)
        }
    }

    private func advanceLoopFrame() {
        guard case .loop = mode, frameCount > 1 else {
            return
        }

        renderedIndex = (renderedIndex + 1) % frameCount
    }

    private func imageForCurrentFrame() -> UIImage? {
        guard frameURLs.indices.contains(renderedIndex) else {
            return nil
        }
        return PostureImageLoader.shared.image(at: frameURLs[renderedIndex])
    }

    private func clamp(_ index: Int) -> Int {
        guard frameCount > 0 else { return 0 }
        return min(max(index, 0), frameCount - 1)
    }

    private func index(for progress: Double) -> Int {
        guard frameCount > 1 else { return 0 }
        let clampedProgress = min(max(progress, 0), 1)
        let raw = Int(Double(frameCount - 1) * clampedProgress)
        return clamp(raw)
    }
}

private final class PostureImageLoader {
    static let shared = PostureImageLoader()

    private let cache = NSCache<NSString, UIImage>()

    private init() {
        cache.countLimit = 120
    }

    func image(at url: URL) -> UIImage? {
        let key = url.path as NSString
        if let cached = cache.object(forKey: key) {
            return cached
        }

        guard let image = UIImage(contentsOfFile: url.path) else {
            return nil
        }

        cache.setObject(image, forKey: key)
        return image
    }
}
