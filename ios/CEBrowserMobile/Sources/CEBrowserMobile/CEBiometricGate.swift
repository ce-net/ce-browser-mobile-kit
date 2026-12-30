import Foundation
import LocalAuthentication

/// The 4 personal-signature passkey locks enforced across CE-Net.
/// None of these actions may execute without interactive hardware verification.
public enum CEPasskeyLock: String, CaseIterable, Sendable {
    case pay = "Pay"
    case signLegal = "SignLegal"
    case permanentDelete = "PermanentDelete"
    case externalSend = "ExternalSend"

    public var summary: String {
        switch self {
        case .pay:
            return "Approve money payout or escrow release"
        case .signLegal:
            return "Sign a legal contract or binding commitment"
        case .permanentDelete:
            return "Authorize permanent deletion of durable state"
        case .externalSend:
            return "Authorize outbound external email or public publish"
        }
    }
}

public enum CEBiometricError: Error, LocalizedError {
    case unavailable(String)
    case denied(String)
    case invalidAction

    public var errorDescription: String? {
        switch self {
        case .unavailable(let reason):
            return "Biometric hardware unavailable: \(reason)"
        case .denied(let reason):
            return "Passkey approval denied (fail-closed): \(reason)"
        case .invalidAction:
            return "Unknown or empty passkey lock action."
        }
    }
}

/// Hardware Face ID / Touch ID gate enforcing CE-Net personal-signature locks.
/// Never auto-approves or bypasses hardware verification.
public final class CEBiometricGate: Sendable {
    public static let primaryApproveURI = URL(string: "ce://approve")!
    public static let fallbackApproveURL = URL(string: "https://apps.ce-net.com/approve")!

    public init() {}

    public func authorize(
        lock: CEPasskeyLock,
        requestReference: String,
        targetURI: String
    ) async throws -> Date {
        let trimmedRef = requestReference.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedRef.isEmpty else {
            throw CEBiometricError.invalidAction
        }

        let context = LAContext()
        context.localizedCancelTitle = "Deny"
        var authError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            throw CEBiometricError.unavailable(authError?.localizedDescription ?? "No biometric or device passcode configured")
        }

        let reason = "[\(lock.rawValue)] \(lock.summary) · ref \(trimmedRef) · \(targetURI)"
        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, error in
                if success {
                    continuation.resume(returning: Date())
                } else {
                    let message = error?.localizedDescription ?? "User cancelled or verification failed"
                    continuation.resume(throwing: CEBiometricError.denied(message))
                }
            }
        }
    }
}
