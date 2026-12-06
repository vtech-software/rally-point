# Rally Point

In-the-moment support for US veterans living with PTSD and anxiety.
Flutter app for iOS and Android. © 2026 V-tech Software LLC.

## What's in this MVP

| Feature | Where |
| --- | --- |
| Help Now: box breathing, 5-4-3-2-1 grounding, muscle release, "how do you feel now" rating | `lib/screens/help_now_screen.dart` |
| Battle buddies: up to 5 contacts, one-tap call or preset texts | `lib/screens/buddies_screen.dart` |
| Crisis access on every screen (988 then 1, text 838255, chat, 911) | `lib/widgets/crisis.dart` |
| Daily check-in (mood, sleep, stress), streak, rough-stretch prompt | `lib/screens/checkin_sheet.dart`, `home_screen.dart` |
| Progress: 14-day mood bars, averages, Help Now calmer rate | `lib/screens/progress_screen.dart` |
| Safety plan builder (Stanley-Brown sections) with crisis-language check | `lib/screens/safety_plan_screen.dart` |
| Support: "Buy us a coffee" in-app tips + US-only PayPal / Cash App links | `lib/screens/support_screen.dart`, `lib/services/tip_service.dart` |
| Settings: privacy, about, delete all data | `lib/screens/settings_screen.dart` |
| Encrypted on-device storage (SQLCipher, key in Keychain/Keystore) | `lib/data/database.dart` |

Business details (crisis numbers, tip product IDs, PayPal / Cash App links) live in `lib/config.dart`.

## First-time setup

1. Install Flutter 3.27 or newer: https://docs.flutter.dev/get-started/install
2. Unzip this folder, open a terminal in it, and generate the platform folders:

   ```
   flutter create --org com.vtechsoftware --project-name rally_point --platforms android,ios .
   ```

   This adds `android/` and `ios/` without touching the files in `lib/`.
   If it also creates `test/widget_test.dart` (the default counter-app test), delete that file.
3. Install packages and run on a phone or emulator:

   ```
   flutter pub get
   flutter test
   flutter run
   ```

## Platform settings to add after step 2

**Android** (`android/app/src/main/AndroidManifest.xml`): add inside `<manifest>` so calls, texts and links work on Android 11+:

```xml
<queries>
  <intent><action android:name="android.intent.action.DIAL" /><data android:scheme="tel" /></intent>
  <intent><action android:name="android.intent.action.SENDTO" /><data android:scheme="smsto" /></intent>
  <intent><action android:name="android.intent.action.VIEW" /><data android:scheme="sms" /></intent>
  <intent><action android:name="android.intent.action.VIEW" /><data android:scheme="https" /></intent>
</queries>
```

In `android/app/build.gradle` (or `build.gradle.kts`), set `minSdk = 23` or higher.

**iOS** (`ios/Runner/Info.plist`): add

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>tel</string>
  <string>sms</string>
  <string>https</string>
</array>
```

Set the iOS deployment target to 13.0 or higher in Xcode.

## Before release

- [ ] Clinician review of all coping scripts, safety-plan wording and the crisis phrase list (`lib/services/crisis_detector.dart`).
- [ ] Create consumable in-app products `coffee_small`, `coffee_large`, `coffee_crew` in App Store Connect and Google Play Console.
- [ ] Add PayPal Business / Cash App for Business URLs in `lib/config.dart` (buttons stay hidden until filled; US storefront only).
- [ ] Re-check App Store and Google Play rules on outside payment links.
- [ ] Add the V-tech Software LLC logo (see comment in `settings_screen.dart` and `pubspec.yaml`).
- [ ] Record calm voice guidance audio (Phase 2) and bundle under `assets/audio/`.
- [ ] Verify crisis numbers against https://www.veteranscrisisline.net/.
