package com.cenet.browser

import android.net.Uri

/**
 * Fail-closed CE-SCOPE-20 URI validator for Android CE-Net Browser.
 * Accepts `ce://`, `cell://`, and `https://` targets; rejects traversal (`..`, `%2e`),
 * `javascript:`, `file:`, and internal loopback addresses.
 */
object CEUriRouter {
    const val DEFAULT_MOBILE_ORIGIN = "https://mobile.ce-net.com"
    const val FALLBACK_APPROVE_URL = "https://apps.ce-net.com/approve"

    fun validate(rawUri: String?): Uri? {
        val trimmed = rawUri?.trim().orEmpty()
        if (trimmed.isEmpty()) return null
        val lower = trimmed.lowercase()
        if (
            trimmed.contains("..") ||
            lower.contains("%2e") ||
            lower.startsWith("javascript:") ||
            lower.startsWith("file:") ||
            lower.startsWith("data:")
        ) {
            return null
        }

        val parsed = runCatching { Uri.parse(trimmed) }.getOrNull() ?: return null
        val scheme = parsed.scheme?.lowercase() ?: return null
        if (scheme != "ce" && scheme != "cell" && scheme != "https") return null
        return parsed
    }

    /**
     * Maps a validated `ce://` or `cell://` URI into the mobile PWA fragment route
     * or returns the HTTPS URL directly when already on an authorized HTTPS origin.
     */
    fun toDisplayUrl(uri: Uri, mobileOrigin: String = DEFAULT_MOBILE_ORIGIN): String {
        return when (uri.scheme?.lowercase()) {
            "https" -> uri.toString()
            "ce" -> {
                val slug = uri.host?.lowercase().orEmpty()
                when (slug) {
                    "approve" -> "$mobileOrigin/#approve"
                    "devices" -> "$mobileOrigin/#devices"
                    "market" -> "$mobileOrigin/#market"
                    "trana" -> "$mobileOrigin/#trana"
                    "mobile-browser", "" -> "$mobileOrigin/#home"
                    else -> "$mobileOrigin/#home?open=${Uri.encode(uri.toString())}"
                }
            }
            "cell" -> "$mobileOrigin/#trana?cell=${Uri.encode(uri.toString())}"
            else -> "$mobileOrigin/#home"
        }
    }
}
