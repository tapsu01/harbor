# Technical Architecture

## Platform

- Language: Swift
- UI: SwiftUI with AppKit bridges where needed
- Minimum target: macOS 14 initially, adjustable after prototype
- Distribution target: notarized direct download first, Mac App Store later if
  sandbox constraints remain acceptable

## Core Design

Harbor should avoid hard-coding local filesystem behavior into the UI. Local
folders and SFTP folders should both be exposed through a shared provider
interface.

```swift
protocol FileProvider {
    var id: FileProviderID { get }
    var displayName: String { get }

    func contents(of directory: FilePath) async throws -> [FileItem]
    func metadata(for path: FilePath) async throws -> FileItem
    func createDirectory(at path: FilePath) async throws
    func rename(_ path: FilePath, to newName: String) async throws -> FilePath
    func delete(_ path: FilePath) async throws
    func move(_ source: FilePath, to destination: FilePath) async throws
    func copy(_ source: FilePath, to destination: FilePath) async throws
    func readableStream(for path: FilePath) async throws -> FileReadStream
    func writableStream(for path: FilePath, options: WriteOptions) async throws -> FileWriteStream
}
```

The UI talks to view models, view models talk to services, and services talk to
providers. Cross-provider operations go through `FileOperationService`.

## Modules

### App

Owns app lifecycle, menus, commands, windows, preferences, and dependency
assembly.

### BrowserUI

SwiftUI views for sidebar, toolbar, path bar, list view, icon grid, inspector,
and transfer queue.

### BrowserCore

View models, navigation history, selection state, sort/filter state, and shared
browser models.

### FileProviders

Provider protocol and concrete implementations:

- `LocalFileProvider`
- `SFTPFileProvider`
- future: `ArchiveFileProvider`, `SMBFileProvider`, `WebDAVFileProvider`

### FileOperations

Copy, move, upload, download, delete, conflict handling, progress reporting,
cancellation, retry, and operation logs.

### Connections

Connection profiles, Keychain references, host key trust, and session lifecycle.

### Persistence

Favorites, recent locations, window state, sidebar ordering, transfer history,
and non-secret connection metadata.

## Local Files

Use Foundation and AppKit APIs:

- `FileManager` for core operations.
- `URLResourceValues` for metadata.
- `NSWorkspace` for open-with and file icons.
- `QLPreviewPanel` for Quick Look.
- FSEvents for directory refresh after external changes.

Deletion should move files to Trash where possible instead of permanent delete.

## SFTP

Preferred implementation path:

1. Prototype with libssh2 through a thin Swift wrapper.
2. Evaluate SwiftNIO SSH if it can provide enough SFTP functionality cleanly.
3. Keep SFTP behind `SFTPClientProtocol` so the UI and provider layer are not
   coupled to a specific library.

SFTP responsibilities:

- Connection and authentication.
- Host key verification.
- Directory listing.
- Stat/lstat.
- Read/write streams.
- Rename, mkdir, rmdir, unlink.
- Reconnect after transient failures.

## Credentials

Store secrets in Keychain:

- Passwords.
- Private key passphrases.
- Optional key material only if user explicitly imports it.

Store non-secrets in app persistence:

- Host.
- Port.
- Username.
- Display name.
- Start directory.
- Authentication type.
- Keychain item reference.

## Transfer Queue

Transfers should be first-class jobs:

- Queued, running, paused, completed, failed, cancelled.
- Byte progress.
- Current speed.
- Estimated remaining time.
- Retry count.
- Source and destination provider IDs.

The queue should support local-local, local-SFTP, SFTP-local, and later
SFTP-SFTP.

## Sandboxing

Direct notarized distribution is recommended for the first working build. Mac
App Store sandboxing can be revisited once core workflows are stable.

If sandboxing is enabled:

- Use security-scoped bookmarks for user-selected folders.
- Avoid assuming full disk access.
- Clearly surface permission issues.

## Error Model

Define app-level errors that preserve underlying detail:

- Permission denied.
- Not found.
- File exists.
- Network unavailable.
- Authentication failed.
- Host key changed.
- Disk full.
- Partial transfer.
- Unsupported operation.

Errors should include recovery actions where possible.

