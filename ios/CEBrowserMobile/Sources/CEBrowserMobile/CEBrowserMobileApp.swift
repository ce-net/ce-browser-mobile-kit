#if canImport(UIKit)
import SwiftUI

@main
public struct CEBrowserMobileApp: App {
    @State private var currentURL: URL = URL(string: "ce://mobile-browser")!
    @State private var addressText: String = "ce://mobile-browser"
    @State private var statusBanner: String?

    private let biometricGate = CEBiometricGate()
    private let transport: any CEMeshTransport = OfflinePairingTransport()

    public init() {}

    public var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                // Single-header mobile omnibox matching Golden CE-Net Browser v0.3.0
                HStack(spacing: 8) {
                    Text("CE")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 5)
                        .background(Color(red: 245 / 255, green: 165 / 255, blue: 36 / 255))
                        .foregroundStyle(Color(red: 11 / 255, green: 14 / 255, blue: 20 / 255))
                        .clipShape(RoundedRectangle(cornerRadius: 4))

                    TextField("ce:// capability or cell://", text: $addressText)
                        .font(.system(size: 16, design: .monospaced))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .foregroundStyle(Color(red: 227 / 255, green: 225 / 255, blue: 221 / 255))
                        .onSubmit { navigateToInput() }

                    Button("Go") { navigateToInput() }
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .frame(minWidth: 44, minHeight: 38)
                        .foregroundStyle(Color(red: 245 / 255, green: 165 / 255, blue: 36 / 255))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(red: 17 / 255, green: 22 / 255, blue: 33 / 255))

                if let statusBanner {
                    Text(statusBanner)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(Color(red: 155 / 255, green: 209 / 255, blue: 107 / 255))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(red: 8 / 255, green: 10 / 255, blue: 15 / 255))
                }

                BrowserWebView(
                    currentURL: currentURL,
                    transport: transport,
                    biometricGate: biometricGate,
                    onNavigate: { url in
                        currentURL = url
                        addressText = url.absoluteString
                    },
                    onStatusMessage: { msg in
                        statusBanner = msg
                    }
                )
            }
            .background(Color(red: 11 / 255, green: 14 / 255, blue: 20 / 255).ignoresSafeArea())
            .preferredColorScheme(.dark)
            .onOpenURL { incoming in
                if let safe = try? CESchemeHandler.validate(url: incoming) {
                    currentURL = safe
                    addressText = safe.absoluteString
                    statusBanner = "Opened deep link \(safe.absoluteString)"
                } else {
                    statusBanner = "Blocked invalid incoming URI (fail-closed)"
                }
            }
        }
    }

    private func navigateToInput() {
        let trimmed = addressText.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = trimmed.contains("://") ? trimmed : "ce://\(trimmed)"
        guard let url = URL(string: normalized),
              let safe = try? CESchemeHandler.validate(url: url) else {
            statusBanner = "Blocked invalid or unsafe URI (use ce:// or cell://)"
            return
        }
        currentURL = safe
        addressText = safe.absoluteString
        statusBanner = nil
    }
}
#endif
