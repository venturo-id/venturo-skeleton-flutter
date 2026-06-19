# Dev Firebase Config — Placeholder

This `GoogleService-Info.plist` is a **placeholder**. It will not work until you register
a dedicated iOS app for the **dev** flavor in the Firebase Console.

## Steps

1. Go to [Firebase Console](https://console.firebase.google.com/) → your project → Add app → iOS.
2. Use bundle ID: `com.venturo.skeleton.dev`
3. Download the generated `GoogleService-Info.plist`.
4. Replace this file with the downloaded one.

The key fields that must change from the placeholder values are:
- `API_KEY` — replace `REPLACE_WITH_DEV_API_KEY`
- `GCM_SENDER_ID` — your project's sender ID
- `GOOGLE_APP_ID` — the real app ID assigned by Firebase
