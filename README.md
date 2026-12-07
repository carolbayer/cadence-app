# Cadence for iPhone and Android

The phone app for Cadence. It's a small shell ([Capacitor](https://capacitorjs.com)) that opens
the live site, https://clients.mydailycadence.app, so anything published in Lovable shows up in the
app at once. A new store version is only needed when something in this repository changes
(the icon, the app's name, sign-in, notifications, new phone permissions).

- App name: **Cadence**
- App ID (iOS bundle ID and Android package): `app.mydailycadence.cadence`
- Owner in the stores: Bayer Real Estate LLC

## What's where

- `capacitor.config.ts`: the app's settings (the site it opens, splash screen).
- `www/`: only the "Cadence can't connect" page shown when the phone is offline.
- `assets/`: the icon and splash screen sources. After changing them, run `npm run assets`.
- `ios/`, `android/`: the native projects. Change them only for things the website can't do.

## Building

Needs Node 24 or later.

```sh
npm ci
npx cap sync        # after any change to capacitor.config.ts or the plugins
```

- Android: `cd android && ./gradlew assembleDebug` (the checks on every pull request do this).
- iPhone: needs Xcode on a Mac, or the cloud build service.

## Phone notifications

Sent through Firebase (project "Cadence App", `cadence-app-a570c`). Each build needs the project's
`GoogleService-Info.plist` (iOS, in `ios/App/App/`) and `google-services.json` (Android, in
`android/app/`), downloaded from Firebase → Project settings. They are kept in the cloud build
service, not in git. iPhone notifications also need Apple's push key uploaded to Firebase →
Cloud Messaging.

## Rules

See [AGENTS.md](AGENTS.md).
