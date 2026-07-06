import Foundation

public struct FileProviderID: Hashable, Sendable, RawRepresentable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public protocol FileProvider: Sendable {
    var id: FileProviderID { get }
    var displayName: String { get }

    func contents(of directory: FilePath) async throws -> [FileItem]
    func metadata(for path: FilePath) async throws -> FileItem
    func createDirectory(at path: FilePath) async throws
    func rename(_ path: FilePath, to newName: String) async throws -> FilePath
    func delete(_ path: FilePath) async throws
}

