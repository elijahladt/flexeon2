# Flexeon

Flexeon is a Flutter mobile rehab companion with:

- Supabase auth and Postgres-backed recovery data
- go_router navigation with onboarding gating
- Riverpod app state
- ML Kit pose detection for exercise sessions
- fl_chart analytics for pain and performance trends

## Project Structure

```text
lib/
  main.dart
  app.dart
  router.dart
  screens/
  services/
  models/
  widgets/
  utils/
```

## Required Setup

1. Install Flutter and confirm `flutter --version`.
2. Run `flutter doctor`.
3. Add your Supabase values at runtime:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://your-project.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Without those values, the app stays in local demo mode so you can still explore the UI flow.

## Supabase

Apply the SQL in this order:

1. `supabase/schema.sql`
2. `supabase/seed.sql`

Recommended auth providers:

- Email/password
- Google
- Apple

OAuth redirect URI used in the scaffold:

```text
flexeon://login-callback/
```

Configure that callback in Supabase, Android, and iOS before testing social sign-in end to end.

## Run Checks

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```
