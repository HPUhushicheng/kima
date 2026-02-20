import Foundation

enum PostureAssetState: Equatable {
    case ready
    case empty
    case missingFolder
    case invalidNaming
}

final class PostureFrameRepository {
    static let shared = PostureFrameRepository()

    private let fileManager: FileManager
    private let postureRootURL: URL?
    private let bundleRootURL: URL?
    private var frameCache: [String: [URL]] = [:]
    private let lock = NSLock()

    init(fileManager: FileManager = .default, bundle: Bundle = .main, postureRootURL: URL? = nil) {
        self.fileManager = fileManager
        self.bundleRootURL = bundle.resourceURL

        if let postureRootURL {
            self.postureRootURL = postureRootURL
        } else {
            self.postureRootURL = bundle.resourceURL?.appendingPathComponent("posture", isDirectory: true)
        }
    }

    func frames(for movement: TaijiMovement) -> [URL] {
        if let cached = cachedFrames(for: movement.pathAssetName) {
            return cached
        }

        let resolved = resolveFrameURLs(for: movement)
        cache(frames: resolved, for: movement.pathAssetName)
        return resolved
    }

    func validation(for movement: TaijiMovement) -> PostureAssetState {
        let candidates = directoryCandidates(for: movement)

        var hasSpecificDirectory = false
        var hasSpecificImageFile = false
        var sawInvalidNaming = false

        for candidate in candidates {
            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: candidate.url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
                continue
            }

            if candidate.isSpecific {
                hasSpecificDirectory = true
            }

            guard let imageURLs = imageFiles(in: candidate.url) else {
                continue
            }

            if candidate.isSpecific {
                if imageURLs.isEmpty {
                    continue
                }

                hasSpecificImageFile = true
                let parsed = parseFrameEntries(from: imageURLs, prefix: movement.pathAssetName)
                if !parsed.isEmpty {
                    return .ready
                }

                sawInvalidNaming = true
                continue
            }

            let matchedPrefix = imageURLs.filter { hasMovementPrefix($0, assetName: movement.pathAssetName) }
            guard !matchedPrefix.isEmpty else {
                continue
            }

            let parsed = parseFrameEntries(from: matchedPrefix, prefix: movement.pathAssetName)
            if !parsed.isEmpty {
                return .ready
            }

            sawInvalidNaming = true
        }

        if sawInvalidNaming {
            return .invalidNaming
        }

        if hasSpecificDirectory {
            return hasSpecificImageFile ? .invalidNaming : .empty
        }

        return .missingFolder
    }

    func invalidate(for assetName: String? = nil) {
        lock.lock()
        defer { lock.unlock() }
        if let assetName {
            frameCache.removeValue(forKey: assetName)
        } else {
            frameCache.removeAll()
        }
    }

    private func resolveFrameURLs(for movement: TaijiMovement) -> [URL] {
        let candidates = directoryCandidates(for: movement)

        for candidate in candidates {
            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: candidate.url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
                continue
            }

            guard let imageURLs = imageFiles(in: candidate.url), !imageURLs.isEmpty else {
                continue
            }

            let sourceURLs: [URL]
            if candidate.isSpecific {
                sourceURLs = imageURLs
            } else {
                sourceURLs = imageURLs.filter { hasMovementPrefix($0, assetName: movement.pathAssetName) }
            }

            guard !sourceURLs.isEmpty else {
                continue
            }

            let entries = parseFrameEntries(from: sourceURLs, prefix: movement.pathAssetName)
            let resolved = entries.sorted(by: { $0.index < $1.index }).map(\.url)
            if !resolved.isEmpty {
                return resolved
            }
        }

        return []
    }

    private func directoryCandidates(for movement: TaijiMovement) -> [DirectoryCandidate] {
        var candidates: [DirectoryCandidate] = []

        if let postureRootURL {
            candidates.append(DirectoryCandidate(url: postureRootURL.appendingPathComponent(movement.pathAssetName, isDirectory: true), isSpecific: true))
            candidates.append(DirectoryCandidate(url: postureRootURL, isSpecific: false))
        }

        if let bundleRootURL {
            candidates.append(DirectoryCandidate(url: bundleRootURL.appendingPathComponent(movement.pathAssetName, isDirectory: true), isSpecific: true))
            candidates.append(DirectoryCandidate(url: bundleRootURL, isSpecific: false))
        }

        var seen: Set<String> = []
        return candidates.filter { candidate in
            let key = candidate.url.path
            return seen.insert(key).inserted
        }
    }

    private func imageFiles(in directoryURL: URL) -> [URL]? {
        guard let urls = try? fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return nil
        }

        return urls.filter { url in
            let ext = url.pathExtension.lowercased()
            return ext == "png" || ext == "jpg" || ext == "jpeg" || ext == "webp"
        }
    }

    private func parseFrameEntries(from imageURLs: [URL], prefix: String) -> [FrameEntry] {
        imageURLs.compactMap { url in
            let fileName = url.deletingPathExtension().lastPathComponent
            guard let index = frameIndex(from: fileName, prefix: prefix) else {
                return nil
            }
            return FrameEntry(index: index, url: url)
        }
    }

    private func frameIndex(from fileName: String, prefix: String) -> Int? {
        let token = "\(prefix)_"
        guard fileName.hasPrefix(token) else {
            return nil
        }

        let suffix = String(fileName.dropFirst(token.count))
        guard !suffix.isEmpty, let index = Int(suffix), index > 0 else {
            return nil
        }

        return index
    }

    private func hasMovementPrefix(_ url: URL, assetName: String) -> Bool {
        let fileName = url.deletingPathExtension().lastPathComponent
        return fileName.hasPrefix("\(assetName)_")
    }

    private func cachedFrames(for key: String) -> [URL]? {
        lock.lock()
        defer { lock.unlock() }
        return frameCache[key]
    }

    private func cache(frames: [URL], for key: String) {
        lock.lock()
        defer { lock.unlock() }
        frameCache[key] = frames
    }

    private struct FrameEntry {
        let index: Int
        let url: URL
    }

    private struct DirectoryCandidate {
        let url: URL
        let isSpecific: Bool
    }
}
