# SportShef

SportShef is a cross-platform fitness, workout, and nutrition application for iOS and Android.

## Current status

**Version 0.1 — Flutter UI prototype.** Five navigable screens: Home, Workouts, Nutrition, Progress, and Profile. The workout checklist and water counter are interactive but **stored only in memory**. All displayed fitness and nutrition numbers are fictional demonstration data. No account registration, cloud sync, food database, AI coach, or paid subscriptions exist yet.

## Design

- Dark theme: `#101010`
- Primary orange: `#FF6B00`
- Language in prototype: Russian (English localization is planned)
- Audience: beginners through advanced users

## Start locally

1. Install the latest stable [Flutter SDK](https://docs.flutter.dev/get-started/install) and the Android/iOS build tools for your computer.
2. Clone this repository.
3. Run `flutter create --platforms=android,ios .` to generate platform runners (the Android and iOS directories are intentionally not committed yet).
4. Run `flutter pub get`.
5. Run `flutter run` on an emulator or device.

On macOS, iOS builds require Xcode and CocoaPods. Android builds require the Android SDK. See `flutter doctor`.

## Test

```bash
flutter analyze
flutter test
```

## Planned roadmap

1. Onboarding, account registration, Supabase integration, and row-level data isolation.
2. Editable workout plans and persistent workout sessions, sets, reps, weights, history.
3. Food database, portions, daily nutrition diary, targets for calories and macros.
4. Progress history, body measurements, trend charts, personal bests.
5. Russian/English localization, accessibility, offline storage and sync.
6. Optional AI coach with safety review, subscriptions, App Store / Google Play release preparation.

## Important

This is a starter prototype, not a production-ready or medically validated fitness application. Do not enter real personal health data until secure authentication, persistence, privacy controls, and legal requirements have been implemented.
