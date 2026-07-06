# Open Decisions

## App Name

Current working name: Harbor.

Alternatives:

- Nautilus Mac
- Dockside
- Pier
- File Harbor

Recommendation: use Harbor unless there is a branding reason to keep Nautilus
in the name.

## Distribution

Options:

- Direct notarized `.dmg`.
- Mac App Store.
- Both.

Recommendation: direct notarized release first. Revisit App Store after the SFTP
and filesystem permission model is stable.

## Minimum macOS Version

Options:

- macOS 13: broader compatibility.
- macOS 14: better SwiftUI baseline.
- macOS 15+: cleaner modern APIs, smaller audience.

Recommendation: start with macOS 14 during development.

## SFTP Library

Options:

- libssh2 wrapper.
- SwiftNIO SSH plus SFTP implementation.
- Shell out to system `sftp`.

Recommendation: prototype with libssh2 wrapper. Avoid shelling out because
progress, cancellation, error handling, and host key trust become harder to make
product-quality.

## Sandbox

Options:

- Unsandboxed direct release.
- Sandboxed from day one.

Recommendation: build the first prototype unsandboxed for speed, but keep the
architecture compatible with security-scoped bookmarks.

## UI Framework

Options:

- SwiftUI-first.
- AppKit-first.
- Hybrid.

Recommendation: SwiftUI-first with AppKit bridges for file browser details,
Quick Look, menus, and advanced table behavior.

## First View

Options:

- Finder-like single pane.
- Commander-style dual pane.
- Single pane with optional split.

Recommendation: single pane by default, optional split pane once SFTP works.

