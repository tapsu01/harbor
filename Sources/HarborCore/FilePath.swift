import Foundation

public struct FilePath: Hashable, Sendable, CustomStringConvertible {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    public var description: String {
        rawValue
    }

    public var lastPathComponent: String {
        (rawValue as NSString).lastPathComponent
    }

    public func appending(_ component: String) -> FilePath {
        FilePath((rawValue as NSString).appendingPathComponent(component))
    }
}

