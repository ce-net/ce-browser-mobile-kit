# CEBrowserMobile — iOS & iPadOS Native SwiftUI Shell

Native SwiftUI wrapper for **CE-Net Browser** on iOS 16+ and iPadOS 16+.

## Architecture

- **`CEBrowserMobileApp.swift`**: Single-header obsidian SwiftUI app with `.onOpenURL` deep-link routing for `ce://` and `cell://`.
- **`CESchemeHandler.swift`**: Custom `WKURLSchemeHandler` resolving `ce://` and `cell://` fail-closed (rejects `..`, `%2e`, `javascript:`, `file:`) through an injectable `CEMeshTransport`.
- **`CEBiometricGate.swift`**: `LocalAuthentication` (`LAContext`) Face ID / Touch ID hardware gate enforcing all 4 personal-signature passkey locks (`Pay`, `SignLegal`, `PermanentDelete`, `ExternalSend`) with zero bypass and routing to `ce://approve` (or `https://apps.ce-net.com/approve` mobile fallback).
- **`BrowserWebView.swift`**: `UIViewRepresentable` `WKWebView` with `ceNativeBridge` script message handler and Golden v0.3.0 `#0b0e14` background.
- **`Info.plist`**: Registers `ce` and `cell` URL schemes (`CFBundleURLTypes`) and `NSFaceIDUsageDescription`.

## Building in Xcode

1. Open Xcode 15+ and create an iOS App project named `CEBrowserMobile` (Bundle ID `com.cenet.browser.mobile`, iOS Deployment Target `16.0`).
2. Add the Swift sources under `Sources/CEBrowserMobile/` (or link this directory as a local Swift Package via `Package.swift`).
3. Merge the `CFBundleURLTypes` (`ce`, `cell`) and `NSFaceIDUsageDescription` entries from `Info.plist` into your app target's `Info.plist`.
4. Inject your post-quantum `ce-scale` `CEMeshTransport` implementation (or point to the authorized HTTPS mobile origin) and run on iPhone / iPad with your Apple Developer team signing profile.
5. Test OS deep linking from Safari or Notes with `ce://mobile-browser`, `ce://trana`, and `ce://approve`.

## License

Dual-licensed under `MIT OR Apache-2.0`.
