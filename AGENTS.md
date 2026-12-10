# How to work on the Cadence phone app

This repository is only the phone-app shell. The app itself lives in
[carolbayer/amy-bayer-coaching](https://github.com/carolbayer/amy-bayer-coaching), whose AGENTS.md
rules apply here too: think first and ask the owner when a choice is hers, keep changes small,
prove each change, never print or commit keys.

- Every change is a Draft pull request against `main`; the owner says when to merge. No force-pushes.
- Keep the shell thin: if something can be done on the website, do it there, not here.
- Only clients.mydailycadence.app opens inside the app (`allowNavigation`); every other link goes
  to the phone's browser.
- Never commit signing keys, provisioning profiles, keystores, App Store Connect API keys,
  `google-services.json`, `GoogleService-Info.plist` or APNs keys. They go in the cloud build service's secrets.
- Don't change the app ID (`app.mydailycadence.cadence`) once it's in a store: it can't be changed
  there.
- After a change, add a note below (what, and why).

## Notes

- Shell (Dec 2026, Carol): Capacitor 9 with Swift Package Manager on iOS, opening
  https://clients.mydailycadence.app; plugins App, Browser, Splash Screen and Status Bar (Browser
  and App are for signing in with Google in a browser sheet, which Google requires; that change
  comes next on the website). Icon and splash from the Cadence mark (assets/, generated with
  @capacitor/assets). Offline page in www/offline.html.
- Sign-in link (Dec 2026, Carol): the app opens app.mydailycadence.cadence://signin links (iOS CFBundleURLTypes in Info.plist; Android an intent filter on MainActivity using @string/custom_url_scheme, host signin), which carry the sealed session back from the Google sign-in sheet (the website's /app-signin; see src/lib/app-signin.ts in amy-bayer-coaching). Capacitor 9's App.swift already passes opened links to the App plugin. CI checks both are registered.
- Phone notifications (Dec 2026, Carol; website side: migration 0089, src/lib/push*.ts in amy-bayer-coaching): @capacitor-firebase/messaging (Firebase Cloud Messaging for iPhone and Android; firebase is its required companion package). iOS: AppDelegate hands the push token and incoming notifications to the plugin, App.entitlements turns on push (aps-environment production; CODE_SIGN_ENTITLEMENTS in both build settings), UIBackgroundModes remote-notification, and the plugin's SPM symlink option (its symlink is git-ignored; `npx cap sync` makes it). Android: no Firebase Analytics. Not in git, added by the cloud build: GoogleService-Info.plist (iOS) and google-services.json (Android), from the Firebase project "Cadence App" (cadence-app-a570c, carolfbayer@gmail.com). Apple's push key is uploaded to Firebase once the developer account is approved. CI checks it's all wired up.
- Cloud builds (Dec 2026, Carol): codemagic.yaml, run by hand on Codemagic (Carol's personal account, free minutes). ios-testflight: npm ci, writes GoogleService-Info.plist from the firebase group's GOOGLE_SERVICE_INFO_PLIST (base64), cap sync, signs with Codemagic's automatic App Store signing (the "Cadence App Store Connect" integration: an App Store Connect API key added in Codemagic), sets the build number to one more than TestFlight's latest (App Store Connect app 6844306864, "My Daily Cadence"; the phone shows "Cadence"), builds and sends it to TestFlight. android-test: same with google-services.json (GOOGLE_SERVICES_JSON), a debug APK. The Xcode project lists GoogleService-Info.plist in the app's resources (the file itself is git-ignored, like capacitor.config.json). Apple Team ID P3TY2XT46G. CI checks the recipe reads and the file is listed.
- Export compliance (Dec 2026, Carol): Info.plist sets ITSAppUsesNonExemptEncryption to false (the app only uses Apple's built-in HTTPS), so TestFlight and App Store builds don't stop at Apple's encryption question. Code signing: Codemagic holds the "Cadence Distribution" certificate and the "Cadence App Store" provisioning profile (reference cadence_app_store), made in Carol's Apple Developer account. CI checks the key is there.
- Google sign-in window (Dec 2026, Carol): the first TestFlight build got stuck after Google sign-in — the browser sheet (SFSafariViewController) never handed app.mydailycadence.cadence://signin back to the app. iOS now uses Apple's sign-in window instead: AppSignIn.swift adds the app's own plugin AppSignIn (start({ url, callbackScheme }) → { url }, ASWebAuthenticationSession, which closes itself and returns the link), registered by CadenceBridgeViewController (CapacitorView uses it). The website uses it when the app has it and keeps the browser sheet otherwise (Android). CI checks the file is in the project and registered.
- iPhone only for the first version (Dec 2026, Carol): TARGETED_DEVICE_FAMILY = 1 in both build settings, so the App Store needs only iPhone screenshots and review; iPad users can still install it (it runs at iPhone size). Set it back to "1,2" to support iPad properly later. CI checks it.
- Microphone (Dec 2026, Carol; website side: src/lib/native-speech.ts in amy-bayer-coaching): Apple's web view has no working speech recognition (WebKit bug 239816), so the app adds @capgo/capacitor-speech-recognition (Capacitor 9; Apple's SFSpeechRecognizer on iPhone, Android's recognizer, RECORD_AUDIO from the plugin) for the quick command and voice debrief mics. Info.plist has NSMicrophoneUsageDescription and NSSpeechRecognitionUsageDescription (iOS closes an app that uses the mic without them). Until a phone has this build, the website keeps using the keyboard's mic there. Needs a new TestFlight build and App Store review. CI checks it's wired up.
- Version 1.1 (Dec 2026, Carol): the microphone build. Apple won't take a new build under an approved version number, so each store update raises MARKETING_VERSION (both build settings) and Android's versionName/versionCode; Codemagic sets the build number itself.
