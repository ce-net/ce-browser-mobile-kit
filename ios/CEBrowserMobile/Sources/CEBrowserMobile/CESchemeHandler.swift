import Foundation
import WebKit

/// Fail-closed transport abstraction for resolving private `ce://` and `cell://` URIs.
/// Production builds inject a post-quantum `ce-scale` tunnel client; offline builds can
/// serve bundled PWA assets cleanly without exposing loopback router URLs in UI.
public protocol CEMeshTransport: Sendable {
    func fetch(uri: URL) async throws -> (Data, String)
}

public enum CESchemeError: Error, LocalizedError {
    case unsupportedScheme(String)
    case unsafePath(String)
    case transportUnavailable(String)

    public var errorDescription: String? {
        switch self {
        case .unsupportedScheme(let scheme):
            return "Blocked unsupported URI scheme (CE-SCOPE-20 fail-closed): \(scheme)"
        case .unsafePath(let path):
            return "Blocked unsafe traversal or malformed path: \(path)"
        case .transportUnavailable(let uri):
            return "No active PQC ce-scale mesh transport for \(uri)"
        }
    }
}

/// Custom WKURLSchemeHandler registering `ce://` and `cell://` inside iOS/iPadOS WKWebView.
public final class CESchemeHandler: NSObject, WKURLSchemeHandler {
    private let transport: any CEMeshTransport
    private var activeTasks: [ObjectIdentifier: Task<Void, Never>] = [:]
    private let lock = NSLock()

    public init(transport: any CEMeshTransport) {
        self.transport = transport
        super.init()
    }

    public static func validate(url: URL) throws -> URL {
        guard let scheme = url.scheme?.lowercased(), scheme == "ce" || scheme == "cell" else {
            throw CESchemeError.unsupportedScheme(url.scheme ?? "<none>")
        }
        let raw = url.absoluteString
        let lower = raw.lowercased()
        if raw.contains("..") || lower.contains("%2e") || lower.contains("javascript:") || lower.contains("file:") {
            throw CESchemeError.unsafePath(raw)
        }
        return url
    }

    public func webView(_ webView: WKWebView, start urlSchemeTask: any WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else {
            urlSchemeTask.didFailWithError(CESchemeError.unsafePath("<empty>"))
            return
        }

        do {
            let safeURL = try Self.validate(url: url)
            let taskID = ObjectIdentifier(urlSchemeTask as AnyObject)
            let worker = Task { [transport] in
                do {
                    let (data, mimeType) = try await transport.fetch(uri: safeURL)
                    guard !Task.isCancelled else { return }
                    let response = URLResponse(
                        url: safeURL,
                        mimeType: mimeType,
                        expectedContentLength: data.count,
                        textEncodingName: mimeType.hasPrefix("text/") || mimeType.contains("json") ? "utf-8" : nil
                    )
                    await MainActor.run {
                        urlSchemeTask.didReceive(response)
                        urlSchemeTask.didReceive(data)
                        urlSchemeTask.didFinish()
                    }
                } catch {
                    guard !Task.isCancelled else { return }
                    await MainActor.run {
                        urlSchemeTask.didFailWithError(error)
                    }
                }
            }
            lock.lock()
            activeTasks[taskID] = worker
            lock.unlock()
        } catch {
            urlSchemeTask.didFailWithError(error)
        }
    }

    public func webView(_ webView: WKWebView, stop urlSchemeTask: any WKURLSchemeTask) {
        let taskID = ObjectIdentifier(urlSchemeTask as AnyObject)
        lock.lock()
        let task = activeTasks.removeValue(forKey: taskID)
        lock.unlock()
        task?.cancel()
    }
}

/// Default offline-safe fallback transport that renders a clean obsidian pairing prompt
/// whenever a PQC `ce-scale` peer transport is not yet attached.
public struct OfflinePairingTransport: CEMeshTransport {
    public init() {}

    public func fetch(uri: URL) async throws -> (Data, String) {
        let escaped = uri.absoluteString
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
        let html = """
        <!doctype html>
        <html lang="en"><head><meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
        <title>CE-Net Browser · \(escaped)</title>
        <style>
          body{margin:0;min-height:100dvh;display:grid;place-items:center;background:#0b0e14;color:#e3e1dd;font:15px/1.5 -apple-system,system-ui,sans-serif;padding:24px}
          main{max-width:460px;background:#111621;border:1px solid rgba(227,225,221,.16);border-radius:8px;padding:20px}
          code{font-family:ui-monospace,Menlo,monospace;color:#f5a524;word-break:break-all}
          h1{margin:0 0 10px;font-size:18px}
          p{margin:0 0 10px;color:#a5acb8}
        </style></head><body><main>
          <h1>CE-Net PQC Transport Required</h1>
          <p>Resolved custom URI: <code>\(escaped)</code></p>
          <p>Connect your enrolled Tailscale + <code>ce-scale</code> post-quantum mesh transport to load live capability content over Ed25519 standing trust.</p>
        </main></body></html>
        """
        return (Data(html.utf8), "text/html")
    }
}
