# Harbor

Harbor is a planned native macOS file manager inspired by GNOME Files
(Nautilus), with first-class SFTP browsing and transfer workflows.

The goal is not to clone Finder. Harbor focuses on fast local navigation,
remote server workflows, clear transfer state, and a calm macOS-native
interface for people who move files between their machine and servers every day.

## Documents

- [Product Plan](docs/product-plan.md)
- [Technical Architecture](docs/technical-architecture.md)
- [Milestone Backlog](docs/milestone-backlog.md)
- [Open Decisions](docs/open-decisions.md)

## Development

Build the core package:

```sh
swift build
```

Run the macOS prototype:

```sh
swift run HarborApp
```

If `swift run HarborApp` only builds and returns to the shell without showing a
window, create a temporary `.app` bundle and open it:

```sh
chmod +x Scripts/build-app-bundle.sh
Scripts/build-app-bundle.sh
open .build/Harbor.app
```

## SFTP Prototype

The current SFTP implementation uses macOS `/usr/bin/sftp` in batch mode. It
supports password auth through a temporary `SSH_ASKPASS` helper, plus SSH-key
based servers and existing SSH agent sessions.

Before connecting in Harbor, it is still useful to trust the host key once in
Terminal if this is your first connection:

```sh
sftp user@example.com
```

If that command asks to trust a new host key, accept it once in Terminal. Then
open Harbor, click **Add SFTP Server**, and enter:

- Name: any display name.
- Host: server hostname or IP.
- Port: usually `22`.
- Username: SSH username.
- Password: optional; used for the current app session and not saved yet.
- Start folder: remote path, for example `.`, `/home/user`, or `/var/www`.
- Identity file path: optional, for example `/Users/you/.ssh/id_ed25519`.

Supported now:

- Browse remote folders.
- Create remote folders.
- Upload local files/folders into the current remote folder.
- Download a selected remote item to `~/Downloads`.
- Delete selected remote files and empty folders.

Not implemented yet:

- Keychain storage for passwords.
- Progress queue.
- Rename UI.
- Non-empty remote folder delete.
- Remote file preview.

Run tests when the active Xcode/Swift toolchain provides XCTest:

```sh
swift test
```
