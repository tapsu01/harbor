# Product Plan

## Product Positioning

Harbor is a macOS file manager for users who frequently work across local
folders and remote SFTP servers. It should feel native to macOS, but borrow the
clarity of Nautilus: simple navigation, multiple views, strong search, and a
predictable mental model.

Finder remains the general-purpose system file browser. Harbor should win when
the user needs a focused workspace for local-to-remote file operations.

## Target Users

- Developers deploying files to Linux servers.
- Designers or operators moving assets to remote machines.
- Power users who want a cleaner SFTP workflow than a standalone transfer app.
- Users who like Nautilus-style navigation but need a macOS-native app.

## Core User Journeys

### Browse Local Files

The user opens Harbor and sees familiar locations: Home, Desktop, Documents,
Downloads, Applications, mounted volumes, and favorites. They can navigate with
a sidebar, breadcrumb path bar, back/forward buttons, keyboard shortcuts, and
search.

### Connect to an SFTP Server

The user creates a connection with host, port, username, authentication method,
and optional start directory. Credentials are stored in Keychain. The server
appears in the sidebar and can be reopened later.

### Move Files Between Local and Remote

The user drags files between a local folder and an SFTP folder. Harbor shows a
transfer queue with progress, speed, remaining time, failures, retry, and
cancel. The user can keep browsing while transfers continue.

### Manage Remote Files

The user can create folders, rename, delete, move, copy, and inspect metadata on
the SFTP server with the same interactions used for local files.

### Preview and Open Files

Local files use Quick Look and default macOS apps. Remote files can be previewed
by downloading to a temporary cache, then opening with Quick Look.

## MVP Scope

- macOS native app shell.
- Sidebar with local locations, favorites, mounted volumes, and SFTP profiles.
- Main browser with list view.
- Basic icon grid view.
- Breadcrumb path bar.
- Local navigation, rename, create folder, move to trash, copy, and move.
- Quick Look for local files.
- SFTP connection manager.
- SFTP browse, upload, download, rename, mkdir, delete.
- Transfer queue with progress, cancel, retry, and error messages.
- Keychain-backed credential storage.

## Post-MVP Scope

- Split pane local/remote mode.
- Tabs.
- Tree list view.
- Remote preview cache.
- Search across local and remote locations.
- Conflict resolution dialog for transfers.
- Sync folder operation.
- Scripts/actions extension system.
- Archive browsing.
- Checksums and transfer verification.
- Batch rename.

## Non-Goals For MVP

- Replacing Finder system-wide.
- Cloud provider integrations.
- SMB/FTP/WebDAV support.
- Full plugin API.
- Mac App Store distribution until sandbox tradeoffs are validated.

## UX Principles

- Keep file operations visible and reversible where possible.
- Treat remote files as normal files, but expose network uncertainty honestly.
- Avoid modal-heavy flows for common actions.
- Make the transfer queue compact but always reachable.
- Prefer native macOS controls, menus, shortcuts, and system integrations.

