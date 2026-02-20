import XCTest
@testable import kima

final class PostureFrameRepositoryTests: XCTestCase {
    private var rootURL: URL!

    override func setUpWithError() throws {
        rootURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("posture-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let rootURL {
            try? FileManager.default.removeItem(at: rootURL)
        }
    }

    func testMissingFolderReturnsMissingFolder() {
        let repository = makeRepository()
        let movement = makeMovement(assetName: "起势")

        XCTAssertEqual(repository.validation(for: movement), .missingFolder)
        XCTAssertTrue(repository.frames(for: movement).isEmpty)
    }

    func testEmptyFolderReturnsEmpty() throws {
        try createMovementFolder(named: "起势")

        let repository = makeRepository()
        let movement = makeMovement(assetName: "起势")

        XCTAssertEqual(repository.validation(for: movement), .empty)
        XCTAssertTrue(repository.frames(for: movement).isEmpty)
    }

    func testFramesAreSortedByNumericSuffix() throws {
        let folder = try createMovementFolder(named: "起势")
        try createFile(named: "起势_3.png", in: folder)
        try createFile(named: "起势_1.png", in: folder)
        try createFile(named: "起势_2.png", in: folder)

        let repository = makeRepository()
        let movement = makeMovement(assetName: "起势")

        let names = repository.frames(for: movement).map(\.lastPathComponent)
        XCTAssertEqual(names, ["起势_1.png", "起势_2.png", "起势_3.png"])
        XCTAssertEqual(repository.validation(for: movement), .ready)
    }

    func testInvalidNamingFilteredWhenAtLeastOneValidFrameExists() throws {
        let folder = try createMovementFolder(named: "起势")
        try createFile(named: "起势_2.png", in: folder)
        try createFile(named: "wrong_1.png", in: folder)

        let repository = makeRepository()
        let movement = makeMovement(assetName: "起势")

        let names = repository.frames(for: movement).map(\.lastPathComponent)
        XCTAssertEqual(names, ["起势_2.png"])
        XCTAssertEqual(repository.validation(for: movement), .ready)
    }

    func testInvalidNamingStateWhenNoValidFrameExists() throws {
        let folder = try createMovementFolder(named: "起势")
        try createFile(named: "起势_one.png", in: folder)
        try createFile(named: "badname.png", in: folder)

        let repository = makeRepository()
        let movement = makeMovement(assetName: "起势")

        XCTAssertTrue(repository.frames(for: movement).isEmpty)
        XCTAssertEqual(repository.validation(for: movement), .invalidNaming)
    }

    private func makeRepository() -> PostureFrameRepository {
        PostureFrameRepository(fileManager: .default, postureRootURL: rootURL)
    }

    private func makeMovement(assetName: String) -> TaijiMovement {
        TaijiMovement(
            id: UUID(),
            name: assetName,
            level: 1,
            duration: 20,
            steps: ["step"],
            breathPattern: "吸-呼",
            pathAssetName: assetName
        )
    }

    private func createMovementFolder(named name: String) throws -> URL {
        let url = rootURL.appendingPathComponent(name, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func createFile(named name: String, in folder: URL) throws {
        let fileURL = folder.appendingPathComponent(name)
        try Data([0x00]).write(to: fileURL)
    }
}
