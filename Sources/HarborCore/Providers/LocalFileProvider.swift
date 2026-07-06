import Foundation

public struct LocalFileProvider: FileProvider, @unchecked Sendable {
    public let id = FileProviderID(rawValue: "local")
    public let displayName = "Local"

    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func contents(of directory: FilePath) async throws -> [FileItem] {
        let url = URL(fileURLWithPath: directory.rawValue)
        var isDirectory: ObjCBool = false

        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory) else {
            throw FileProviderError.notFound(directory)
        }

        guard isDirectory.boolValue else {
            throw FileProviderError.notDirectory(directory)
        }

        let keys: Set<URLResourceKey> = [
            .isDirectoryKey,
            .isSymbolicLinkKey,
            .isRegularFileKey,
            .fileSizeKey,
            .contentModificationDateKey,
            .creationDateKey,
            .isHiddenKey
        ]

        let urls = try fileManager.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: Array(keys),
            options: []
        )

        return try urls
            .map { try item(for: $0) }
            .sorted { lhs, rhs in
                if lhs.kind == .directory, rhs.kind != .directory {
                    return true
                }
                if lhs.kind != .directory, rhs.kind == .directory {
                    return false
                }
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
    }

    public func metadata(for path: FilePath) async throws -> FileItem {
        let url = URL(fileURLWithPath: path.rawValue)

        guard fileManager.fileExists(atPath: url.path) else {
            throw FileProviderError.notFound(path)
        }

        return try item(for: url)
    }

    public func createDirectory(at path: FilePath) async throws {
        let url = URL(fileURLWithPath: path.rawValue)

        if fileManager.fileExists(atPath: url.path) {
            throw FileProviderError.alreadyExists(path)
        }

        try fileManager.createDirectory(at: url, withIntermediateDirectories: false)
    }

    public func rename(_ path: FilePath, to newName: String) async throws -> FilePath {
        let sourceURL = URL(fileURLWithPath: path.rawValue)

        guard fileManager.fileExists(atPath: sourceURL.path) else {
            throw FileProviderError.notFound(path)
        }

        let destinationURL = sourceURL
            .deletingLastPathComponent()
            .appendingPathComponent(newName)
        let destinationPath = FilePath(destinationURL.path)

        if fileManager.fileExists(atPath: destinationURL.path) {
            throw FileProviderError.alreadyExists(destinationPath)
        }

        try fileManager.moveItem(at: sourceURL, to: destinationURL)
        return destinationPath
    }

    public func delete(_ path: FilePath) async throws {
        let url = URL(fileURLWithPath: path.rawValue)

        guard fileManager.fileExists(atPath: url.path) else {
            throw FileProviderError.notFound(path)
        }

        try fileManager.trashItem(at: url, resultingItemURL: nil)
    }

    private func item(for url: URL) throws -> FileItem {
        let values = try url.resourceValues(forKeys: [
            .isDirectoryKey,
            .isSymbolicLinkKey,
            .isRegularFileKey,
            .fileSizeKey,
            .contentModificationDateKey,
            .creationDateKey,
            .isHiddenKey
        ])

        return FileItem(
            path: FilePath(url.path),
            name: url.lastPathComponent,
            kind: kind(from: values),
            byteSize: values.fileSize.map(Int64.init),
            modifiedAt: values.contentModificationDate,
            createdAt: values.creationDate,
            isHidden: values.isHidden ?? false
        )
    }

    private func kind(from values: URLResourceValues) -> FileItem.Kind {
        if values.isDirectory == true {
            return .directory
        }
        if values.isSymbolicLink == true {
            return .symbolicLink
        }
        if values.isRegularFile == true {
            return .file
        }
        return .other
    }
}
