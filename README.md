# CE-Net Browser Mobile Kit (`ce-browser-mobile-kit`)

> **Internet with security for agents — on iPhone, iPad, and Android.**

Open-source mobile wrapper kit and standalone PWA architecture for **CE-Net Browser**, faithful to the Golden CE-Net Browser `v0.3.0` obsidian visual system (`#0b0e14` ground, `#e3e1dd` bone ink, `#f5a524` amber & `#9bd16b` jade accents) and the `TRANA-CAP-CONTENT-1.0` / `CE-SCOPE-20` capability architecture.

## What Is Included

1. **Live Installable Mobile PWA (`ce://mobile-browser`, `cell:ce.mobile_browser@1.0.0`)**
   - Standalone installable Web App (`manifest.webmanifest`, offline-first `sw.js`, 192×192 & 512×512 PNG + SVG icons, iOS/iPadOS `viewport-fit=cover`, `>=44px` tap targets, `16px` zero-zoom omnibox).
   - Single-header `ce://` / `cell://` omnibox, bookmark strip, bottom mobile dock (`Home`, `Devices`, `Market`, `Trana`, `Approve`), Active Mesh Devices cards, Tailscale + PQC `ce-scale` pairing flow, 13-app flagship capability launcher, and biometric passkey handoff.
2. **iOS / iPadOS Native SwiftUI Shell (`ios/CEBrowserMobile/`)**
   - `WKWebView` with custom `WKURLSchemeHandler` for `ce://` and `cell://`.
   - `LocalAuthentication` (Face ID / Touch ID) hardware gate enforcing all 4 personal-signature passkey locks (`Pay`, `SignLegal`, `PermanentDelete`, `ExternalSend`).
   - `Info.plist` URL scheme registration (`ce`, `cell`) + `Package.swift` & Xcode guide.
3. **Android Native Kotlin + TWA Shell (`android/CEBrowserMobile/`)**
   - Kotlin `WebView` + Chrome Custom Tabs / Trusted Web Activity (TWA) hybrid shell.
   - `AndroidManifest.xml` deep-link intent filters for `ce://` and `cell://`.
   - `BiometricPrompt` hardware gate enforcing all 4 personal-signature passkey locks + fail-closed `CEUriRouter`.

## Security Guarantees (Fail-Closed by Design)

- **Zero Loopback Leaks:** UI, manifests, and native shells address capabilities strictly via `ce://<slug>` and `cell://` URIs over post-quantum `ce-scale` transports.
- **CE-SCOPE-20 Default-Deny:** Unknown schemes (`javascript:`, `file:`, `data:`) and path traversal (`..`, `%2e`) are rejected fail-closed before any transport call.
- **4 Hardware Personal-Signature Passkey Locks:** `Pay`, `SignLegal`, `PermanentDelete`, and `ExternalSend` strictly require interactive hardware authentication (`Face ID`, `Touch ID`, `BiometricPrompt`, or WebAuthn hardware key via `ce://approve`). Native hooks never auto-approve or sign unseen payloads.
- **Zero Hardcoded Secrets or Personal Paths:** Clean open-source distribution ready for public forks and enterprise audits.

## Quick Start

- **Instant Mobile Install (No Store Needed):** Open `ce://mobile-browser` (or the authorized public HTTPS route once published) and tap **Install to Home Screen**.
- **iOS / iPadOS Native Build:** See [`ios/CEBrowserMobile/README.md`](ios/CEBrowserMobile/README.md).
- **Android Native / TWA Build:** See [`android/CEBrowserMobile/README.md`](android/CEBrowserMobile/README.md).

## License

Dual-licensed under **MIT OR Apache-2.0**. See [`LICENSE-MIT`](LICENSE-MIT) and [`LICENSE-APACHE`](LICENSE-APACHE).
