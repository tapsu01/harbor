import Foundation

public struct SFTPConnectionProfile: Identifiable, Codable, Equatable, Hashable, Sendable {
    public var id: UUID
    public var displayName: String
    public var host: String
    public var port: Int
    public var username: String
    public var startPath: String
    public var identityFilePath: String?
    public var password: String?

    private enum CodingKeys: String, CodingKey {
        case id
        case displayName
        case host
        case port
        case username
        case startPath
        case identityFilePath
    }

    public init(
        id: UUID = UUID(),
        displayName: String,
        host: String,
        port: Int = 22,
        username: String,
        startPath: String = ".",
        identityFilePath: String? = nil,
        password: String? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.host = host
        self.port = port
        self.username = username
        self.startPath = startPath.isEmpty ? "." : startPath
        self.identityFilePath = identityFilePath?.isEmpty == true ? nil : identityFilePath
        self.password = password?.isEmpty == true ? nil : password
    }

    public var endpoint: String {
        "\(username)@\(host)"
    }
}
