package com.cenet.browser

import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity

/**
 * The 4 personal-signature passkey locks enforced across CE-Net.
 * Hardware BiometricPrompt verification is mandatory; zero bypass path exists.
 */
enum class CEPasskeyLock(val label: String, val summary: String) {
    PAY("Pay", "Approve money payout or escrow release"),
    SIGN_LEGAL("SignLegal", "Sign a legal contract or binding commitment"),
    PERMANENT_DELETE("PermanentDelete", "Authorize irreversible deletion of durable state"),
    EXTERNAL_SEND("ExternalSend", "Authorize outbound external email or public publish");

    companion object {
        fun fromRaw(raw: String?): CEPasskeyLock? =
            entries.firstOrNull { it.label.equals(raw?.trim(), ignoreCase = false) }
    }
}

class CEBiometricGate(private val activity: FragmentActivity) {
    private val authenticators =
        BiometricManager.Authenticators.BIOMETRIC_STRONG or
            BiometricManager.Authenticators.DEVICE_CREDENTIAL

    fun canAuthenticate(): Boolean {
        val manager = BiometricManager.from(activity)
        return manager.canAuthenticate(authenticators) == BiometricManager.BIOMETRIC_SUCCESS
    }

    fun requestApproval(
        lock: CEPasskeyLock,
        requestRef: String,
        targetUri: String,
        onVerified: () -> Unit,
        onDenied: (String) -> Unit
    ) {
        val cleanRef = requestRef.trim()
        if (cleanRef.isEmpty()) {
            onDenied("Rejected empty request reference (fail-closed)")
            return
        }
        if (!canAuthenticate()) {
            onDenied("Strong biometric or device credential not configured")
            return
        }

        val executor = ContextCompat.getMainExecutor(activity)
        val prompt = BiometricPrompt(
            activity,
            executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                    onVerified()
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    onDenied("Passkey denied: $errString")
                }

                override fun onAuthenticationFailed() {
                    onDenied("Biometric verification did not match")
                }
            }
        )

        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle("CE-Net Lock · ${lock.label}")
            .setSubtitle("${lock.summary} (ref: $cleanRef)")
            .setDescription("Target: $targetUri")
            .setAllowedAuthenticators(authenticators)
            .build()

        prompt.authenticate(info)
    }
}
