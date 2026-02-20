import SwiftUI
import UIKit

struct FlowPreviewSplashView: View {
    let onFinished: () -> Void

    @State private var didStart = false
    @State private var isExiting = false
    @State private var flowPhase = false
    @State private var titleOpacity = 0.0
    @State private var titleOffset: CGFloat = 16
    @State private var showcaseTiles: [FlowPreviewTile] = []

    private let postureRepository = PostureFrameRepository.shared
    private let totalDuration: TimeInterval = 3.2
    private let fadeOutDuration: TimeInterval = 0.32
    private let phi: CGFloat = 1.61803398875

    var body: some View {
        GeometryReader { proxy in
            let sideInset = min(max(proxy.size.width * 0.028, 10), 20)
            let spacing = min(max(proxy.size.width * 0.02, 9), 14)

            ZStack {
                Color(red: 0.07, green: 0.07, blue: 0.11)
                    .ignoresSafeArea()

                ambientLights(in: proxy)

                FlowPreviewMosaic(
                    tiles: showcaseTiles,
                    canvasSize: proxy.size,
                    sideInset: sideInset,
                    spacing: spacing
                )
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .black, location: 0.04),
                            .init(color: .black, location: 0.94),
                            .init(color: .clear, location: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .offset(y: flowPhase ? -proxy.size.height * 0.02 : 0)

                VStack(spacing: 8) {
                    Spacer()

                    Text("Kima")
                        .font(.system(size: 34, weight: .semibold, design: .rounded))
                        .tracking(1.4)
                        .foregroundStyle(Color.white.opacity(0.95))

                    Text(L10n.tr("splash.flow.subtitle", "Flowing Frame Preview"))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.72))
                }
                .padding(.bottom, max(proxy.safeAreaInsets.bottom + (14 * phi), 30))
                .opacity(titleOpacity)
                .offset(y: titleOffset)
            }
            .ignoresSafeArea()
        }
        .opacity(isExiting ? 0 : 1)
        .statusBarHidden(true)
        .onAppear {
            startIfNeeded()
        }
    }

    @ViewBuilder
    private func ambientLights(in proxy: GeometryProxy) -> some View {
        RadialGradient(
            colors: [
                Color(red: 0.50, green: 0.42, blue: 1.0).opacity(flowPhase ? 0.26 : 0.1),
                .clear
            ],
            center: .center,
            startRadius: 12,
            endRadius: 380
        )
        .frame(width: 560, height: 560)
        .offset(x: flowPhase ? -130 : -70, y: flowPhase ? -220 : -170)
        .blur(radius: 24)

        RadialGradient(
            colors: [
                Color(red: 0.22, green: 0.62, blue: 0.96).opacity(flowPhase ? 0.22 : 0.08),
                .clear
            ],
            center: .center,
            startRadius: 8,
            endRadius: 320
        )
        .frame(width: 460, height: 460)
        .offset(x: flowPhase ? 120 : 70, y: flowPhase ? 250 : 300)
        .blur(radius: 26)

        LinearGradient(
            colors: [
                Color.clear,
                Color(red: 0.07, green: 0.07, blue: 0.11).opacity(0.42),
                Color(red: 0.06, green: 0.06, blue: 0.1).opacity(0.98)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: proxy.size.height * 0.56)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }

    private func startIfNeeded() {
        guard !didStart else { return }
        didStart = true

        prepareShowcaseTilesIfNeeded()

        withAnimation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true)) {
            flowPhase = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.easeOut(duration: 0.34)) {
                titleOpacity = 1
                titleOffset = 0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration) {
            finish()
        }
    }

    private func prepareShowcaseTilesIfNeeded() {
        guard showcaseTiles.isEmpty else { return }

        let movements = TaijiMovement.sample
        let heightFactors: [CGFloat] = [0.95, 1.0, 1.12, 1.21, 1.28, 1.36, 1.08, 1.16]
        var generated: [FlowPreviewTile] = []

        for index in 0..<42 {
            let movement = movements[index % movements.count]
            let frames = postureRepository.frames(for: movement)
            guard !frames.isEmpty else { continue }

            generated.append(
                FlowPreviewTile(
                    movementName: movement.name,
                    frameURLs: frames,
                    seed: index * 11,
                    heightFactor: heightFactors[index % heightFactors.count],
                    fps: 1.2 + (Double(index % 4) * 0.16)
                )
            )
        }

        if generated.isEmpty {
            generated = (0..<42).map { index in
                FlowPreviewTile.placeholder(
                    seed: index,
                    heightFactor: heightFactors[index % heightFactors.count]
                )
            }
        }

        showcaseTiles = generated
    }

    private func finish() {
        guard !isExiting else { return }

        withAnimation(.easeInOut(duration: fadeOutDuration)) {
            isExiting = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + fadeOutDuration) {
            onFinished()
        }
    }
}

private struct FlowPreviewTile {
    let movementName: String
    let frameURLs: [URL]
    let seed: Int
    let heightFactor: CGFloat
    let fps: Double

    static func placeholder(seed: Int, heightFactor: CGFloat) -> FlowPreviewTile {
        FlowPreviewTile(
            movementName: L10n.tr("movement.placeholder.taiji", "Taiji"),
            frameURLs: [],
            seed: seed,
            heightFactor: heightFactor,
            fps: 2
        )
    }
}

private struct FlowPreviewMosaic: View {
    let tiles: [FlowPreviewTile]
    let canvasSize: CGSize
    let sideInset: CGFloat
    let spacing: CGFloat

    private var columnCount: Int {
        let minColumnWidth: CGFloat = 82
        let available = canvasSize.width - (sideInset * 2)
        let fit = Int((available + spacing) / (minColumnWidth + spacing))
        return min(5, max(3, fit))
    }

    private var columnWidth: CGFloat {
        let totalSpacing = spacing * CGFloat(columnCount - 1)
        let available = canvasSize.width - (sideInset * 2) - totalSpacing
        return max(72, available / CGFloat(columnCount))
    }

    var body: some View {
        let contentWidth = (columnWidth * CGFloat(columnCount)) + (spacing * CGFloat(columnCount - 1))

        HStack(alignment: .top, spacing: spacing) {
            ForEach(0..<columnCount, id: \.self) { column in
                FlowPreviewColumn(
                    tiles: tilesForColumn(column),
                    direction: column.isMultiple(of: 2) ? .up : .down,
                    duration: 19.0 + (Double(column) * 1.8),
                    width: columnWidth,
                    spacing: spacing,
                    viewportHeight: canvasSize.height * 1.24
                )
            }
        }
        .frame(width: contentWidth, alignment: .leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.leading, sideInset)
        .padding(.trailing, sideInset)
        .offset(x: -1, y: 0)
        .offset(y: -canvasSize.height * 0.09)
        .clipped()
    }

    private func tilesForColumn(_ column: Int) -> [FlowPreviewTile] {
        let fallbackFactors: [CGFloat] = [0.95, 1.0, 1.12, 1.21, 1.28, 1.36, 1.08, 1.16]
        guard !tiles.isEmpty else {
            return (0..<9).map { index in
                FlowPreviewTile.placeholder(
                    seed: (column * 100) + index,
                    heightFactor: fallbackFactors[(index + column) % fallbackFactors.count]
                )
            }
        }

        var columnTiles = tiles.enumerated().filter { $0.offset % columnCount == column }.map(\.element)
        guard !columnTiles.isEmpty else {
            return (0..<9).map { index in
                FlowPreviewTile.placeholder(
                    seed: (column * 100) + index,
                    heightFactor: fallbackFactors[(index + column) % fallbackFactors.count]
                )
            }
        }

        let source = columnTiles
        while columnTiles.count < 9 {
            columnTiles.append(source[columnTiles.count % source.count])
        }

        return columnTiles
    }
}

private enum FlowPreviewDirection {
    case up
    case down
}

private struct FlowPreviewColumn: View {
    let tiles: [FlowPreviewTile]
    let direction: FlowPreviewDirection
    let duration: Double
    let width: CGFloat
    let spacing: CGFloat
    let viewportHeight: CGFloat

    @State private var offset: CGFloat = 0
    @State private var didStart = false

    private var cycleHeight: CGFloat {
        let tileHeight = tiles.reduce(CGFloat.zero) { partial, tile in
            partial + (tile.heightFactor * width)
        }
        return max(tileHeight + (CGFloat(max(tiles.count - 1, 0)) * spacing), 1)
    }

    private var renderTiles: [(id: String, tile: FlowPreviewTile)] {
        (0...1).flatMap { segment in
            tiles.enumerated().map { index, tile in
                ("\(segment)-\(index)-\(tile.seed)", tile)
            }
        }
    }

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(renderTiles, id: \.id) { item in
                FlowPreviewTileCard(tile: item.tile, cornerRadius: width * 0.18)
                    .frame(width: width, height: item.tile.heightFactor * width)
            }
        }
        .frame(width: width, height: viewportHeight, alignment: .top)
        .offset(y: offset)
        .clipped()
        .onAppear {
            startIfNeeded()
        }
    }

    private func startIfNeeded() {
        guard !didStart else { return }
        didStart = true

        let seedShift = CGFloat((tiles.first?.seed ?? 0) % 56)

        if direction == .up {
            offset = -seedShift
            withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                offset = -(cycleHeight + seedShift)
            }
        } else {
            offset = -(cycleHeight - seedShift)
            withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                offset = seedShift
            }
        }
    }
}

private struct FlowPreviewTileCard: View {
    let tile: FlowPreviewTile
    let cornerRadius: CGFloat

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.52)) { context in
            let time = context.date.timeIntervalSinceReferenceDate + Double(tile.seed)
            let highlightShift = CGFloat(sin(time * 0.46)) * 24

            ZStack {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.98))

                if let image = image(for: context.date) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding(6)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.white)
                        .saturation(1.03)
                        .contrast(1.01)
                } else {
                    LinearGradient(
                        colors: [
                            Color(red: 0.84, green: 0.85, blue: 0.89),
                            Color(red: 0.72, green: 0.73, blue: 0.78)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    Image(systemName: "figure.mind.and.body")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.34))
                }
            }
            .overlay {
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.white.opacity(0.2),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .rotationEffect(.degrees(10))
                .offset(x: highlightShift)
                .blendMode(.screen)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 0.9)
            )
            .shadow(color: Color.black.opacity(0.22), radius: 7, x: 0, y: 4)
        }
    }

    private func image(for date: Date) -> UIImage? {
        guard !tile.frameURLs.isEmpty else {
            return nil
        }

        let tick = Int(date.timeIntervalSinceReferenceDate * tile.fps)
        let index = abs(tick + tile.seed) % tile.frameURLs.count
        return FlowPreviewImageLoader.shared.image(at: tile.frameURLs[index])
    }
}

private final class FlowPreviewImageLoader {
    static let shared = FlowPreviewImageLoader()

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

struct FlowPreviewSplashView_Previews: PreviewProvider {
    static var previews: some View {
        FlowPreviewSplashView(onFinished: {})
    }
}
