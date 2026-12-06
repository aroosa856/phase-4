# ClubSync (CS3014 Phase 4) - working application

Flutter front end built from the Figma design. No back end: data comes from `assets/data/clubsync.json`
and is kept in memory (see `lib/state/app_state.dart`).

## Run
1. `flutter create clubsync` (needs Flutter 3.22 or newer)
2. Copy `lib/`, `assets/`, `pubspec.yaml`, `README.md` over the new project
3. Delete `test/widget_test.dart` (the default test no longer matches the app)
4. `flutter pub get`, then `flutter run`
5. APK for submission: `flutter build apk --release` -> build/app/outputs/flutter-apk/app-release.apk

## Core tasks
- T1 Create an event (venue): Events tab (S-16) > venue card > S-17 pick a Free slot > S-18 Send Request > Alerts
- T2 Assign a task (register + teammates): Home (S-04) > event > S-07 > S-08 > S-09 > S-10 > S-11 > S-12
- T3 Complete my task (payment proof): My Passes (S-14) > Photo Walk (Pending) > S-12 > dialog > submitted > Alerts (S-23)

## Test data
- Roll numbers for teammates: 23F-1021 (Ali Raza), 23F-1044 (Sara Khan), 24F-0801 (Hira Noor), 24F-0812 (Usman Tariq)
- Phone: 03001234567
- Free event (GDG Study Jam) skips payment and goes straight to the QR pass (S-13)
- Career Fair is full: shows the waitlist banner and Join Waitlist

## Demo tools (Profile tab)
Switches for: no internet (error states, upload failed, send failed), empty data, large receipt (>5 MB).
Screens reload when you switch, so you can show every state in the demo video.

## Project layout
- `lib/theme.dart` colours, type and spacing from the Figma design system
- `lib/widgets/` reusable components (inputs, buttons, cards, state messages)
- `lib/screens/` one file per Figma screen
- `lib/state/app_state.dart` mock data store and actions
- `lib/utils/validators.dart` validation rules and exact messages from Section 5
