# How to work on the Cadence phone app

This repository is only the phone-app shell. The app itself lives in
[carolbayer/amy-bayer-coaching](https://github.com/carolbayer/amy-bayer-coaching), whose AGENTS.md
rules apply here too: think first and ask the owner when a choice is hers, keep changes small,
prove each change, never print or commit keys.

- Every change is a Draft pull request against `main`; the owner says when to merge. No force-pushes.
- Keep the shell thin: if something can be done on the website, do it there, not here.
- Only clients.mydailycadence.app opens inside the app (`allowNavigation`); every other link goes
  to the phone's browser.
- Never commit signing keys, provisioning profiles, keystores, `google-services.json` or
  APNs keys. They go in the cloud build service's secrets.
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
