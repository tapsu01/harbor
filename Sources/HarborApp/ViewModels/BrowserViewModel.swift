import AppKit
import Foundation
import HarborCore
import Observation

@MainActor
@Observable
final class BrowserViewModel {
    struct BrowserLocation: Hashable {
        enum Kind: Hashable {
            case local
            case sftp(SFTPConnectionProfile)
        }

        var kind: Kind
        var path: FilePath
    }

    struct SidebarLocation: Identifiable, Hashable {
        let id: String
        let title: String
        let systemImage: String
        let location: BrowserLocation
    }

    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private let localProvider: LocalFileProvider
    private let profileStore: SFTPProfileStore

    var currentLocation: BrowserLocation
    var items: [FileItem] = []
    var selection: FileItem.ID?
    var loadState: LoadState = .idle
    var backStack: [BrowserLocation] = []
    var forwardStack: [BrowserLocation] = []
    var showingAddSFTPServer = false

    let sidebarLocations: [SidebarLocation]

    init(localProvider: LocalFileProvider = LocalFileProvider(), profileStore: SFTPProfileStore = SFTPProfileStore()) {
        self.localProvider = localProvider
        self.profileStore = profileStore
        let homeURL = FileManager.default.homeDirectoryForCurrentUser
        self.currentLocation = BrowserLocation(kind: .local, path: FilePath(homeURL.path))
        self.sidebarLocations = Self.makeSidebarLocations(homeURL: homeURL)
    }

    var sftpProfiles: [SFTPConnectionProfile] {
        profileStore.profiles
    }

    var currentPath: FilePath {
        currentLocation.path
    }

    var currentProvider: any FileProvider {
        switch currentLocation.kind {
        case .local:
            return localProvider
        case .sftp(let profile):
            return SFTPFileProvider(profile: profile)
        }
    }

    var canGoBack: Bool {
        !backStack.isEmpty
    }

    var canGoForward: Bool {
        !forwardStack.isEmpty
    }

    var title: String {
        switch currentLocation.kind {
        case .local:
            return currentPath.lastPathComponent.isEmpty ? currentPath.rawValue : currentPath.lastPathComponent
        case .sftp(let profile):
            let name = currentPath.lastPathComponent
            return name.isEmpty || currentPath.rawValue == "/" || currentPath.rawValue == "." ? profile.displayName : name
        }
    }

    var isRemote: Bool {
        if case .sftp = currentLocation.kind {
            return true
        }

        return false
    }

    var selectedItem: FileItem? {
        guard let selection else {
            return nil
        }

        return items.first { $0.id == selection }
    }

    var canDownloadSelection: Bool {
        isRemote && selectedItem != nil
    }

    func load() async {
        loadState = .loading

        do {
            items = try await currentProvider.contents(of: currentPath)
            selection = nil
            loadState = .loaded
        } catch {
            items = []
            loadState = .failed(Self.message(for: error))
        }
    }

    func refresh() {
        Task {
            await load()
        }
    }

    func open(_ item: FileItem) {
        if item.kind == .directory {
            navigate(to: BrowserLocation(kind: currentLocation.kind, path: item.path))
            return
        }

        if case .local = currentLocation.kind {
            NSWorkspace.shared.open(URL(fileURLWithPath: item.path.rawValue))
        } else {
            loadState = .failed("Remote file preview is not implemented yet. Download support is the next step.")
        }
    }

    func navigate(to path: FilePath) {
        navigate(to: BrowserLocation(kind: currentLocation.kind, path: path))
    }

    func navigate(to location: BrowserLocation) {
        guard location != currentLocation else {
            return
        }

        backStack.append(currentLocation)
        forwardStack.removeAll()
        currentLocation = location
        refresh()
    }

    func openSFTPProfile(_ profile: SFTPConnectionProfile) {
        navigate(to: BrowserLocation(kind: .sftp(profile), path: FilePath(profile.startPath)))
    }

    func addSFTPProfile(_ profile: SFTPConnectionProfile) {
        profileStore.add(profile)
        openSFTPProfile(profile)
    }

    func goBack() {
        guard let previous = backStack.popLast() else {
            return
        }

        forwardStack.append(currentLocation)
        currentLocation = previous
        refresh()
    }

    func goForward() {
        guard let next = forwardStack.popLast() else {
            return
        }

        backStack.append(currentLocation)
        currentLocation = next
        refresh()
    }

    func goUp() {
        let parentPath = parent(of: currentPath)

        guard parentPath != currentPath else {
            return
        }

        navigate(to: BrowserLocation(kind: currentLocation.kind, path: parentPath))
    }

    func createFolder() {
        Task {
            let baseName = "Untitled Folder"
            var candidate = currentPath.appending(baseName)
            var index = 2

            while !isRemote, FileManager.default.fileExists(atPath: candidate.rawValue) {
                candidate = currentPath.appending("\(baseName) \(index)")
                index += 1
            }

            do {
                try await currentProvider.createDirectory(at: candidate)
                await load()
                selection = candidate
            } catch {
                loadState = .failed(Self.message(for: error))
            }
        }
    }

    func downloadSelectedItem() {
        guard case .sftp(let profile) = currentLocation.kind, let item = selectedItem else {
            return
        }

        Task {
            do {
                let downloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                let destination = uniqueDestinationURL(for: item.name, in: downloads)
                try await SFTPFileProvider(profile: profile).download(item.path, to: destination)
                NSWorkspace.shared.activateFileViewerSelecting([destination])
            } catch {
                loadState = .failed(Self.message(for: error))
            }
        }
    }

    func uploadFilesToCurrentRemoteFolder() {
        guard case .sftp(let profile) = currentLocation.kind else {
            return
        }

        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true

        guard panel.runModal() == .OK else {
            return
        }

        Task {
            do {
                let provider = SFTPFileProvider(profile: profile)

                for url in panel.urls {
                    try await provider.upload(url, to: currentPath)
                }

                await load()
            } catch {
                loadState = .failed(Self.message(for: error))
            }
        }
    }

    func deleteSelectedItem() {
        guard let item = selectedItem else {
            return
        }

        Task {
            do {
                if case .sftp(let profile) = currentLocation.kind, item.kind == .directory {
                    try await SFTPFileProvider(profile: profile).deleteDirectory(item.path)
                } else {
                    try await currentProvider.delete(item.path)
                }

                await load()
            } catch {
                loadState = .failed(Self.message(for: error))
            }
        }
    }

    func renameSelectedItem() {
        guard let item = selectedItem, let newName = promptForNewName(currentName: item.name) else {
            return
        }

        Task {
            do {
                let renamedPath = try await currentProvider.rename(item.path, to: newName)
                await load()
                selection = renamedPath
            } catch {
                loadState = .failed(Self.message(for: error))
            }
        }
    }

    private static func makeSidebarLocations(homeURL: URL) -> [SidebarLocation] {
        let fileManager = FileManager.default
        let urls: [(String, String, URL)] = [
            ("home", "Home", homeURL),
            ("desktop", "Desktop", homeURL.appendingPathComponent("Desktop")),
            ("documents", "Documents", homeURL.appendingPathComponent("Documents")),
            ("downloads", "Downloads", homeURL.appendingPathComponent("Downloads")),
            ("applications", "Applications", URL(fileURLWithPath: "/Applications"))
        ]

        return urls.compactMap { id, title, url in
            guard fileManager.fileExists(atPath: url.path) else {
                return nil
            }

            return SidebarLocation(
                id: id,
                title: title,
                systemImage: systemImage(for: id),
                location: BrowserLocation(kind: .local, path: FilePath(url.path))
            )
        }
    }

    private func parent(of path: FilePath) -> FilePath {
        if path.rawValue == "." || path.rawValue == "/" {
            return path
        }

        if isRemote, !path.rawValue.hasPrefix("/") {
            let parts = path.rawValue.split(separator: "/").map(String.init)
            guard parts.count > 1 else {
                return FilePath(".")
            }

            return FilePath(parts.dropLast().joined(separator: "/"))
        }

        let url = URL(fileURLWithPath: path.rawValue)
        return FilePath(url.deletingLastPathComponent().path)
    }

    private func uniqueDestinationURL(for fileName: String, in directory: URL) -> URL {
        let baseURL = directory.appendingPathComponent(fileName)

        guard FileManager.default.fileExists(atPath: baseURL.path) else {
            return baseURL
        }

        let name = baseURL.deletingPathExtension().lastPathComponent
        let pathExtension = baseURL.pathExtension
        var index = 2

        while true {
            let candidateName = pathExtension.isEmpty ? "\(name) \(index)" : "\(name) \(index).\(pathExtension)"
            let candidateURL = directory.appendingPathComponent(candidateName)

            if !FileManager.default.fileExists(atPath: candidateURL.path) {
                return candidateURL
            }

            index += 1
        }
    }

    private func promptForNewName(currentName: String) -> String? {
        let alert = NSAlert()
        alert.messageText = "Rename"
        alert.informativeText = "Enter a new name."
        alert.addButton(withTitle: "Rename")
        alert.addButton(withTitle: "Cancel")

        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 320, height: 24))
        textField.stringValue = currentName
        alert.accessoryView = textField

        let response = alert.runModal()
        guard response == .alertFirstButtonReturn else {
            return nil
        }

        let value = textField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty, value != currentName, !value.contains("/") else {
            return nil
        }

        return value
    }

    private static func systemImage(for id: String) -> String {
        switch id {
        case "home":
            return "house"
        case "desktop":
            return "display"
        case "documents":
            return "doc.text"
        case "downloads":
            return "arrow.down.circle"
        case "applications":
            return "app.badge"
        default:
            return "folder"
        }
    }

    private static func message(for error: Error) -> String {
        if let providerError = error as? FileProviderError {
            switch providerError {
            case .notFound(let path):
                return "Cannot find \(path.rawValue)."
            case .notDirectory(let path):
                return "\(path.rawValue) is not a folder."
            case .alreadyExists(let path):
                return "\(path.rawValue) already exists."
            case .permissionDenied(let path):
                return "Permission denied for \(path.rawValue)."
            case .unsupportedOperation(let operation):
                return "\(operation) is not supported yet."
            case .underlying(let message):
                return message
            }
        }

        return error.localizedDescription
    }
}
