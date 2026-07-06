# Milestone Backlog

## M0: Project Foundation

- Create Xcode project or Swift Package workspace.
- Define app target and test target.
- Add lint/format decision.
- Add base app shell.
- Add module boundaries.
- Add CI placeholder.

Exit criteria: app launches with a basic window and sidebar placeholder.

## M1: Local Browser

- Implement `FileProvider` models.
- Implement `LocalFileProvider`.
- Implement sidebar local locations.
- Implement directory list view.
- Implement navigation history.
- Implement breadcrumb path bar.
- Implement sort by name, kind, size, modified date.
- Implement create folder.
- Implement rename.
- Implement move to trash.
- Implement open with default app.
- Implement Quick Look for selected local file.

Exit criteria: usable local file browser for everyday navigation.

## M2: Local File Operations

- Implement transfer/job model.
- Implement local copy.
- Implement local move.
- Implement duplicate.
- Implement operation progress UI.
- Implement cancel for long operations.
- Implement conflict detection.
- Implement basic replace/skip/keep-both conflict actions.

Exit criteria: local operations are visible, cancellable, and recoverable.

## M3: SFTP Connection MVP

- Choose SFTP library.
- Implement connection profile model.
- Implement Keychain credential storage.
- Implement connection dialog.
- Implement host key trust flow.
- Implement `SFTPClientProtocol`.
- Implement `SFTPFileProvider.contents`.
- Implement remote stat metadata.
- Implement remote navigation.

Exit criteria: user can save and browse an SFTP server.

Current prototype note: SFTP browsing is implemented through macOS
`/usr/bin/sftp` with SSH key, agent authentication, or a temporary
`SSH_ASKPASS` helper for password auth. This makes the feature usable before
introducing libssh2 or SwiftNIO SSH, but Keychain storage still belongs to the
production implementation.

## M4: SFTP Operations

- Implement remote mkdir.
- Implement remote rename.
- Implement remote delete.
- Implement upload local to SFTP.
- Implement download SFTP to local.
- Implement transfer progress from stream reads/writes.
- Implement retry after transient network failure.
- Implement cancel upload/download.

Exit criteria: SFTP file management is practical for daily use.

## M5: Split Pane and Tabs

- Implement tab model.
- Implement new tab, close tab, restore last tab.
- Implement split pane mode.
- Allow drag-drop between panes.
- Persist window layout.

Exit criteria: local-to-remote workflows are faster than Finder plus separate
SFTP client.

## M6: Search and Polish

- Implement local filename search.
- Add Spotlight-backed metadata search where available.
- Implement bounded recursive remote search.
- Add icons/thumbnails.
- Add inspector panel.
- Add keyboard shortcuts.
- Add preferences.

Exit criteria: app feels cohesive and ready for private beta.

## M7: Beta Hardening

- Large directory performance.
- Permission edge cases.
- Network interruption tests.
- Transfer verification.
- Crash logging.
- Notarized build.
- Auto-update decision.

Exit criteria: private beta build can be shared outside the development machine.
