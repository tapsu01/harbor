import Foundation

public struct SFTPCommandClient: Sendable {
    public enum ClientError: Error, Equatable, Sendable {
        case commandFailed(String)
        case invalidListing(String)
    }

    private let executablePath: String

    public init(executablePath: String = "/usr/bin/sftp") {
        self.executablePath = executablePath
    }

    public func listDirectory(_ path: FilePath, profile: SFTPConnectionProfile) async throws -> [FileItem] {
        let output = try await run(commands: ["cd \(quote(path.rawValue))", "ls -la"], profile: profile)
        return try parseListing(output, directory: path)
    }

    public func createDirectory(_ path: FilePath, profile: SFTPConnectionProfile) async throws {
        _ = try await run(commands: ["mkdir \(quote(path.rawValue))"], profile: profile)
    }

    public func delete(_ path: FilePath, profile: SFTPConnectionProfile) async throws {
        _ = try await run(commands: ["rm \(quote(path.rawValue))"], profile: profile)
    }

    public func deleteDirectory(_ path: FilePath, profile: SFTPConnectionProfile) async throws {
        _ = try await run(commands: ["rmdir \(quote(path.rawValue))"], profile: profile)
    }

    public func rename(_ source: FilePath, to destination: FilePath, profile: SFTPConnectionProfile) async throws {
        _ = try await run(commands: ["rename \(quote(source.rawValue)) \(quote(destination.rawValue))"], profile: profile)
    }

    public func download(_ remotePath: FilePath, to localURL: URL, profile: SFTPConnectionProfile) async throws {
        _ = try await run(commands: ["get -p \(quote(remotePath.rawValue)) \(quote(localURL.path))"], profile: profile)
    }

    public func upload(_ localURL: URL, to remoteDirectory: FilePath, profile: SFTPConnectionProfile) async throws {
        _ = try await run(
            commands: [
                "cd \(quote(remoteDirectory.rawValue))",
                "put -pr \(quote(localURL.path))"
            ],
            profile: profile
        )
    }

    private func run(commands: [String], profile: SFTPConnectionProfile) async throws -> String {
        try await Task.detached(priority: .userInitiated) {
            let process = Process()
            let stdin = Pipe()
            let stdout = Pipe()
            let stderr = Pipe()
            let askPassURL = try makeAskPassScriptIfNeeded(for: profile)
            defer {
                if let askPassURL {
                    try? FileManager.default.removeItem(at: askPassURL)
                }
            }

            process.executableURL = URL(fileURLWithPath: executablePath)
            process.arguments = arguments(for: profile)
            process.environment = environment(askPassURL: askPassURL)
            process.standardInput = stdin
            process.standardOutput = stdout
            process.standardError = stderr

            try process.run()

            let batch = (commands + ["bye"]).joined(separator: "\n") + "\n"
            if let data = batch.data(using: .utf8) {
                stdin.fileHandleForWriting.write(data)
            }
            try? stdin.fileHandleForWriting.close()

            process.waitUntilExit()

            let output = String(data: stdout.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
            let error = String(data: stderr.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""

            guard process.terminationStatus == 0 else {
                throw ClientError.commandFailed(cleanError(error: error, output: output))
            }

            return output
        }.value
    }

    private func arguments(for profile: SFTPConnectionProfile) -> [String] {
        var arguments = [
            "-q",
            "-oStrictHostKeyChecking=accept-new",
            "-P",
            String(profile.port)
        ]

        if profile.password == nil {
            arguments.insert("-oBatchMode=yes", at: 1)
        }

        if let identityFilePath = profile.identityFilePath, !identityFilePath.isEmpty {
            arguments.append(contentsOf: ["-i", identityFilePath])
        }

        arguments.append(profile.endpoint)
        return arguments
    }

    private func environment(askPassURL: URL?) -> [String: String] {
        var environment = ProcessInfo.processInfo.environment

        if let askPassURL {
            environment["SSH_ASKPASS"] = askPassURL.path
            environment["SSH_ASKPASS_REQUIRE"] = "force"
            environment["DISPLAY"] = environment["DISPLAY"] ?? "localhost:0"
        }

        return environment
    }

    private func makeAskPassScriptIfNeeded(for profile: SFTPConnectionProfile) throws -> URL? {
        guard let password = profile.password, !password.isEmpty else {
            return nil
        }

        let delimiter = "HARBOR_PASSWORD_\(UUID().uuidString.replacingOccurrences(of: "-", with: ""))"
        let script = """
        #!/bin/sh
        cat <<'\(delimiter)'
        \(password)
        \(delimiter)
        """

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("harbor-askpass-\(UUID().uuidString).sh")

        try script.write(to: url, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: url.path)
        return url
    }

    private func parseListing(_ output: String, directory: FilePath) throws -> [FileItem] {
        let lines = output
            .split(separator: "\n", omittingEmptySubsequences: true)
            .map(String.init)
            .filter { !$0.hasPrefix("sftp>") }

        return try lines.compactMap { line in
            guard let first = line.first, ["-", "d", "l"].contains(first) else {
                return nil
            }

            let parts = line.split(separator: " ", maxSplits: 8, omittingEmptySubsequences: true).map(String.init)
            guard parts.count >= 9 else {
                throw ClientError.invalidListing(line)
            }

            let name = parts[8]
            guard name != ".", name != ".." else {
                return nil
            }

            let visibleName = name.components(separatedBy: " -> ").first ?? name
            let kind: FileItem.Kind
            switch first {
            case "d":
                kind = .directory
            case "l":
                kind = .symbolicLink
            default:
                kind = .file
            }

            return FileItem(
                path: directory.appending(visibleName),
                name: visibleName,
                kind: kind,
                byteSize: Int64(parts[4]),
                modifiedAt: nil,
                createdAt: nil,
                isHidden: visibleName.hasPrefix(".")
            )
        }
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

    private func quote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    private func cleanError(error: String, output: String) -> String {
        let combined = [error, output]
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if combined.isEmpty {
            return "SFTP command failed."
        }

        if combined.localizedCaseInsensitiveContains("Permission denied") {
            return "Permission denied. Check the username, password, SSH key, or server authentication settings."
        }

        if combined.localizedCaseInsensitiveContains("Host key verification failed") {
            return "Host key verification failed. Try connecting once with ssh or sftp in Terminal, then retry."
        }

        return combined
    }
}
