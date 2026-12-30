#if canImport(UIKit)
import SwiftUI
import UIKit
import WebKit

/// WKWebView wrapper configured for CE-Net Browser on iOS & iPadOS:
/// - Custom WKURLSchemeHandler for `ce://` and `cell://`
/// - Native JS bridge `ceNativeBridge` for Face ID / Touch ID passkey locks
/// - Golden v0.3.0 obsidian `#0b0e14` background with zero white flash
public struct BrowserWebView: UIViewRepresentable {
    public let currentURL: URL
    public let transport: any CEMeshTransport
    public let biometricGate: CEBiometricGate
    public let onNavigate: (URL) -> Void
    public let onStatusMessage: (String) -> Void

    public init(
        currentURL: URL,
        transport: any CEMeshTransport = OfflinePairingTransport(),
        biometricGate: CEBiometricGate = CEBiometricGate(),
        onNavigate: @escaping (URL) -> Void,
        onStatusMessage: @escaping (String) -> Void
    ) {
        self.currentURL = currentURL
        self.transport = transport
        self.biometricGate = biometricGate
        self.onNavigate = onNavigate
        self.onStatusMessage = onStatusMessage
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(biometricGate: biometricGate, onNavigate: onNavigate, onStatusMessage: onStatusMessage)
    }

    public func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        let schemeHandler = CESchemeHandler(transport: transport)
        config.setURLSchemeHandler(schemeHandler, forURLScheme: "ce")
        config.setURLSchemeHandler(schemeHandler, forURLScheme: "cell")

        config.userContentController.add(context.coordinator, name: "ceNativeBridge")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        let obsidian = UIColor(red: 11.0 / 255.0, green: 14.0 / 255.0, blue: 20.0 / 255.0, alpha: 1.0)
        webView.backgroundColor = obsidian
        webView.scrollView.backgroundColor = obsidian
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: currentURL))
        context.coordinator.lastLoadedURL = currentURL
        return webView
    }

    public func updateUIView(_ webView: WKWebView, context: Context) {
        if context.coordinator.lastLoadedURL != currentURL {
            context.coordinator.lastLoadedURL = currentURL
            webView.load(URLRequest(url: currentURL))
        }
    }

    public final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var lastLoadedURL: URL?
        private let biometricGate: CEBiometricGate
        private let onNavigate: (URL) -> Void
        private let onStatusMessage: (String) -> Void

        init(
            biometricGate: CEBiometricGate,
            onNavigate: @escaping (URL) -> Void,
            onStatusMessage: @escaping (String) -> Void
        ) {
            self.biometricGate = biometricGate
            self.onNavigate = onNavigate
            self.onStatusMessage = onStatusMessage
        }

        public func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url,
                  let scheme = url.scheme?.lowercased() else {
                decisionHandler(.cancel)
                return
            }
            if scheme == "ce" || scheme == "cell" || scheme == "https" {
                decisionHandler(.allow)
            } else {
                onStatusMessage("Blocked disallowed scheme: \(scheme)")
                decisionHandler(.cancel)
            }
        }

        public func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            guard message.name == "ceNativeBridge",
                  let payload = message.body as? [String: Any],
                  let action = payload["action"] as? String else {
                return
            }

            switch action {
            case "openUri":
                if let raw = payload["uri"] as? String, let url = URL(string: raw) {
                    Task { @MainActor in
                        onNavigate(url)
                    }
                }
            case "biometricGate":
                guard let lockName = payload["lock"] as? String,
                      let lock = CEPasskeyLock(rawValue: lockName),
                      let ref = payload["ref"] as? String else {
                    onStatusMessage("Passkey gate rejected malformed lock request")
                    return
                }
                let target = (payload["target"] as? String) ?? "ce://approve"
                Task {
                    do {
                        _ = try await biometricGate.authorize(lock: lock, requestReference: ref, targetURI: target)
                        await MainActor.run {
                            onStatusMessage("Verified \(lock.rawValue) via Face ID / Touch ID — routing to ce://approve")
                            onNavigate(CEBiometricGate.primaryApproveURI)
                        }
                    } catch {
                        await MainActor.run {
                            onStatusMessage(error.localizedDescription)
                        }
                    }
                }
            default:
                onStatusMessage("Ignored unknown bridge action")
            }
        }
    }
}
#endif
