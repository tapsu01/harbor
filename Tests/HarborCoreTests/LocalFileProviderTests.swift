import Foundation
@testable import HarborCore
import XCTest

final class LocalFileProviderTests: XCTestCase {
    func testListsDirectoryContentsWithDirectoriesFirst() async throws {
        let root = try TestDirectory()
        try FileManager.default.createDirectory(
            at: root.url.appendingPathComponent("Folder"),
            withIntermediateDirectories: false
        )
        FileManager.default.createFile(
            atPath: root.url.appendingPathComponent("note.txt").path,
            contents: Data("hello".utf8)
        )

        let provider = LocalFileProvider()
        let items = try await provider.contents(of: FilePath(root.url.path))

        XCTAssertEqual(items.map(\.name), ["Folder", "note.txt"])
        XCTAssertEqual(items.first?.kind, .directory)
    }

    func testRenamesExistingItem() async throws {
        let root = try TestDirectory()
        let source = root.url.appendingPathComponent("old.txt")
        FileManager.default.createFile(atPath: source.path, contents: Data())

        let provider = LocalFileProvider()
        let renamed = try await provider.rename(FilePath(source.path), to: "new.txt")

        XCTAssertEqual(renamed.lastPathComponent, "new.txt")
        XCTAssertTrue(FileManager.default.fileExists(atPath: root.url.appendingPathComponent("new.txt").path))
    }

    func testThrowsWhenListingMissingDirectory() async throws {
        let provider = LocalFileProvider()
        let missing = FilePath("/tmp/harbor-missing-\(UUID().uuidString)")

        do {
            _ = try await provider.contents(of: missing)
            XCTFail("Expected missing path to throw")
        } catch let error as FileProviderError {
            XCTAssertEqual(error, .notFound(missing))
        }
    }
}

private struct TestDirectory {
    let url: URL

    init() throws {
        url = FileManager.default.temporaryDirectory
            .appendingPathComponent("harbor-tests")
            .appendingPathComponent(UUID().uuidString)

        try FileManager.default.createDirectory(
            at: url,
            withIntermediateDirectories: true
        )
    }
}

