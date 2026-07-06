import Foundation

public struct SFTPFileProvider: FileProvider {
    public let id: FileProviderID
    public let displayName: String

    private let profile: SFTPConnectionProfile
    private let client: SFTPCommandClient

    public init(profile: SFTPConnectionProfile, client: SFTPCommandClient = SFTPCommandClient()) {
        self.profile = profile
        self.client = client
        self.id = FileProviderID(rawValue: "sftp:\(profile.id.uuidString)")
        self.displayName = profile.displayName
    }

    public func contents(of directory: FilePath) async throws -> [FileItem] {
        do {
            return try await client.listDirectory(directory, profile: profile)
        } catch let error as SFTPCommandClient.ClientError {
            throw FileProviderError.underlying(Self.message(for: error))
        }
    }

    public func metadata(for path: FilePath) async throws -> FileItem {
        let parent = parentPath(for: path)
        let name = path.lastPathComponent
        let items = try await contents(of: parent)

        guard let item = items.first(where: { $0.name == name }) else {
            throw FileProviderError.notFound(path)
        }

        return item
    }

    public func createDirectory(at path: FilePath) async throws {
        do {
            try await client.createDirectory(path, profile: profile)
        } catch let error as SFTPCommandClient.ClientError {
            throw FileProviderError.underlying(Self.message(for: error))
        }
    }

    public func rename(_ path: FilePath, to newName: String) async throws -> FilePath {
        let destination = parentPath(for: path).appending(newName)

        do {
            try await client.rename(path, to: destination, profile: profile)
            return destination
        } catch let error as SFTPCommandClient.ClientError {
            throw FileProviderError.underlying(Self.message(for: error))
        }
    }

    public func delete(_ path: FilePath) async throws {
        do {
            try await client.delete(path, profile: profile)
        } catch let error as SFTPCommandClient.ClientError {
            throw FileProviderError.underlying(Self.message(for: error))
        }
    }

    public func deleteDirectory(_ path: FilePath) async throws {
        do {
            try await client.deleteDirectory(path, profile: profile)
        } catch let error as SFTPCommandClient.ClientError {
            throw FileProviderError.underlying(Self.message(for: error))
        }
    }

    public func download(_ remotePath: FilePath, to localURL: URL) async throws {
        do {
            try await client.download(remotePath, to: localURL, profile: profile)
        } catch let error as SFTPCommandClient.ClientError {
            throw FileProviderError.underlying(Self.message(for: error))
        }
    }

    public func upload(_ localURL: URL, to remoteDirectory: FilePath) async throws {
        do {
            try await client.upload(localURL, to: remoteDirectory, profile: profile)
        } catch let error as SFTPCommandClient.ClientError {
            throw FileProviderError.underlying(Self.message(for: error))
        }
    }

    private func parentPath(for path: FilePath) -> FilePath {
        let url = URL(fileURLWithPath: path.rawValue)
        return FilePath(url.deletingLastPathComponent().path)
    }

    private static func message(for error: SFTPCommandClient.ClientError) -> String {
        switch error {
        case .commandFailed(let message):
            return message
        case .invalidListing(let line):
            return "Could not parse SFTP listing: \(line)"
        }
    }
}
