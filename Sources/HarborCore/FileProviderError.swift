import Foundation

public enum FileProviderError: Error, Equatable, Sendable {
    case notFound(FilePath)
    case notDirectory(FilePath)
    case alreadyExists(FilePath)
    case permissionDenied(FilePath)
    case unsupportedOperation(String)
    case underlying(String)
}

