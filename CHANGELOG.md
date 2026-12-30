# Changelog

All notable changes to `ce-browser-mobile-kit` are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and Semantic Versioning.

## [v1.0.0] - 2026-12-30

### Added
- Native iOS / iPadOS SwiftUI shell (`ios/CEBrowserMobile/`) with `WKURLSchemeHandler` for `ce://` and `cell://`, `LocalAuthentication` Face ID / Touch ID hardware gate for all 4 personal-signature passkey locks (`Pay`, `SignLegal`, `PermanentDelete`, `ExternalSend`), `Info.plist` URL scheme registration, and `Package.swift`.
- Native Android Kotlin + Trusted Web Activity (TWA) shell (`android/CEBrowserMobile/`) with `AndroidManifest.xml` deep-link intent filters for `ce://` and `cell://`, fail-closed `CEUriRouter`, and `BiometricPrompt` hardware gate for all 4 passkey locks.
- Golden CE-Net Browser `v0.3.0` obsidian visual tokens, installable PWA architecture (`ce://mobile-browser`), and `CE-SCOPE-20` default-deny scheme validation.
- Dual open-source licensing (`MIT OR Apache-2.0`).

### Verification
- Secret scan: `0` secrets, `0` personal paths, `0` loopback `:7780` leaks across all tracked files.

### Rollback Target
- Initial release (`v1.0.0`). Revert via `git checkout v1.0.0`.
