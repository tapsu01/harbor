import Foundation

public struct FileItem: Identifiable, Hashable, Sendable {
    public enum Kind: String, Hashable, Sendable {
        case file
        case directory
        case symbolicLink
        case other
    }

    public let id: FilePath
    public let path: FilePath
    public let name: String
    public let kind: Kind
    public let byteSize: Int64?
    public let modifiedAt: Date?
    public let createdAt: Date?
    public let isHidden: Bool

    public init(
        path: FilePath,
        name: String,
        kind: Kind,
        byteSize: Int64?,
        modifiedAt: Date?,
        createdAt: Date?,
        isHidden: Bool
    ) {
        self.id = path
        self.path = path
        self.name = name
        self.kind = kind
        self.byteSize = byteSize
        self.modifiedAt = modifiedAt
        self.createdAt = createdAt
        self.isHidden = isHidden
    }
}

