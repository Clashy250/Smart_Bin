# Google Maps setup for Smart_Bin

This document explains how to configure Google Maps for Android and iOS and how to keep API keys out of version control.

## Android

1. Add your API key to `android/local.properties` (or the root `local.properties`) with a line like:

```
GOOGLE_MAPS_API_KEY=YOUR_REAL_API_KEY_HERE
```

2. I updated `android/app/build.gradle.kts` to read the `GOOGLE_MAPS_API_KEY` manifest placeholder and `AndroidManifest.xml` now uses `${GOOGLE_MAPS_API_KEY}`.

3. Make sure the Maps SDK for Android is enabled in Google Cloud Console and billing is enabled for the project.

4. Use an emulator with Google Play services (Google APIs) or a real device when testing maps.

5. Run the app:

```powershell
flutter clean; flutter pub get; flutter run
```

6. If the map is still blank, check the device logs for authorization or API key errors (see below).

## iOS

1. Add your API key to `ios/Runner/Info.plist` using the key `GOOGLE_MAPS_API_KEY` (example below). Do NOT commit the real key.

```xml
<key>GOOGLE_MAPS_API_KEY</key>
<string>YOUR_REAL_API_KEY_HERE</string>
```

2. I updated `ios/Runner/AppDelegate.swift` to automatically pick up the `GOOGLE_MAPS_API_KEY` value and call `GMSServices.provideAPIKey(...)`. That means you don't need to edit source to add the key; just put it in `Info.plist`.

3. Ensure the Maps SDK for iOS is enabled in Google Cloud Console and billing is enabled.

4. Run `pod install` inside `ios/` if necessary (Flutter usually runs it for you):

```bash
cd ios; pod install
```

## Quick log checks

- Android (Windows PowerShell):

```powershell
adb logcat -s FlutterActivity GoogleMapsAndroidApi:* *:S
```

Search the output for messages mentioning "Authorization" or "API key".

## Notes about key restrictions

- If you restrict the key to Android apps, include your package name and SHA-1 fingerprint in the restriction.
- For iOS, restrict by bundle identifier.
- If you restrict incorrectly, the maps will remain blank.

## Keeping keys out of VCS

- Use `local.properties` (Android) and do NOT commit it.
- For iOS you may keep a local-only `Info.plist` or use environment-based build scripts; be mindful not to commit your key.

## Troubleshooting

- Blank/white map on Android usually means the API key is missing/invalid or Maps SDK not enabled.
- Gray map tiles on iOS usually means API key missing/invalid.

If you'd like, I can also:
- Add a `local.properties.template` file to the repo root (done),
- Add a small README section in the main `README.md` linking to this guide, or
- Help you test logs and interpret any errors you paste here.
