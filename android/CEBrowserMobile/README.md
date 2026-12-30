# CEBrowserMobile — Android Native Kotlin & CustomTabs/TWA Shell

Native Kotlin WebView + Chrome Custom Tabs / Trusted Web Activity (TWA) shell for **CE-Net Browser** on Android 8.0+ (`minSdk 26`, `compileSdk 34`).

## Architecture

- **`AndroidManifest.xml`**: Registers `ACTION_VIEW` + `BROWSABLE` deep-link intent filters for `ce://` and `cell://`, disables cleartext HTTP (`usesCleartextTraffic="false"`), and declares `USE_BIOMETRIC`.
- **`CEUriRouter.kt`**: Fail-closed `CE-SCOPE-20` URI validator blocking `..`, `%2e`, `javascript:`, `file:`, and `data:`.
- **`CEBiometricGate.kt`**: Hardware `BiometricPrompt` (`BIOMETRIC_STRONG | DEVICE_CREDENTIAL`) enforcing all 4 personal-signature passkey locks (`Pay`, `SignLegal`, `PermanentDelete`, `ExternalSend`) with zero bypass.
- **`MainActivity.kt`**: Edge-to-edge obsidian `#0b0e14` WebView + `CENativeBridge` + CustomTabs/TWA launcher for hardware WebAuthn approval queues (`https://apps.ce-net.com/approve`).

## Building with Gradle

1. Open `android/CEBrowserMobile/` in Android Studio (or build on an Android SDK Linux worker with JDK 17 + Gradle 8.7+):
   ```bash
   gradle assembleDebug
   # Or signed release AAB/APK:
   gradle bundleRelease
   ```
2. For Trusted Web Activity (TWA) fullscreen verification on Play Store, publish `/.well-known/assetlinks.json` containing your Android signing SHA-256 fingerprint on your authorized HTTPS origin (`https://mobile.ce-net.com`).
3. Test `ce://` and `cell://` OS deep links via ADB:
   ```bash
   adb shell am start -a android.intent.action.VIEW -d "ce://mobile-browser" com.cenet.browser
   adb shell am start -a android.intent.action.VIEW -d "ce://approve" com.cenet.browser
   ```

## License

Dual-licensed under `MIT OR Apache-2.0`.
