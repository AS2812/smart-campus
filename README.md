# Smart Campus

**Flutter mobile app · Fall 2026 Mobile Computing project**

Smart Campus brings student profiles, campus announcements, and Alexandria weather into one app. This repository contains the integrated work completed so far; the offline schedule contribution is still pending its author's pull request.

## Team progress

| Contributor | Student ID | Contribution | Status |
| --- | --- | --- | --- |
| Ahmed Shaker | `23010069` | App shell, navigation, and Firestore student profiles | Complete |
| Ismail Hesham | `23011024` | Live announcements and Alexandria weather | Complete |
| Forat Hatem | `23010037` | Firebase setup and email/password authentication | Complete |
| Ahmed Mohamed Ibrahim | — | Offline schedule | Pending pull request |

## Included features

### Student profile and navigation

- Responsive navigation switches between a bottom bar and drawer.
- Scrollable pages respect safe areas and support larger text sizes.
- Student profiles are stored at `users/{uid}` in Cloud Firestore. Students can update their name and photo URL; invalid or empty image URLs fall back to initials.
- Firestore rules restrict profile access to its owner.

### Authentication

- Students can register, log in, and log out with email and password.
- Registration collects a name, validates the email and password, and creates the student's Firestore profile.
- Signed-in sessions persist across app restarts.
- The form disables inputs while submitting, supports password-manager autofill, and announces errors to screen readers.
- Common Firebase Auth errors are shown in clear language.

Forat's authentication contribution was merged in [pull request #5](https://github.com/AS2812/smart-campus/pull/5).

### Announcements and weather

- Announcements stream from Firebase Realtime Database at `/announcements`. Signed-in users can read the feed; client writes are disabled by the database rules.
- Campus Info displays current temperature, humidity, and wind speed for **Alexandria, Egypt** using Open-Meteo, with loading, offline, and retry states.

## Firebase setup

The repository includes the hosted Firebase client settings in `firebase.web.json` and the native iOS settings in `ios/Runner/GoogleService-Info.plist`. The client settings identify the Firebase project; access is controlled by Firebase Authentication and the database rules.

1. Enable **Email/Password** under Firebase Console → **Authentication** → **Sign-in method**.
2. Run the app with the hosted settings:

   ```sh
   flutter run --dart-define-from-file=firebase.web.json
   ```

   On iOS, Firebase can also initialize from the bundled `GoogleService-Info.plist` when hosted Dart defines are not supplied.

For local debug work, start the configured emulators:

```sh
firebase emulators:start --project demo-smart-campus
```

When no hosted settings are supplied, debug builds connect to the emulators on ports `9099` (Auth), `8080` (Firestore), and `9000` (Realtime Database). The default host is `10.0.2.2` for the Android emulator.

## Contribution files

| Contributor | Main files |
| --- | --- |
| Ahmed Shaker | `lib/main.dart`, `lib/widgets/page_list.dart`, `lib/services/profile_store.dart`, `lib/screens/profile_screen.dart`, `firestore.rules` |
| Ismail Hesham | `lib/models/announcement.dart`, `lib/models/weather.dart`, `lib/screens/home_screen.dart`, `lib/screens/campus_info_screen.dart`, `lib/services/weather_service.dart`, `database.rules.json` |
| Forat Hatem | `lib/services/firebase_setup.dart`, `lib/screens/auth_screen.dart`, `firebase.json`, `firebase.web.json` |

The remaining offline schedule work will be integrated from Ahmed Mohamed Ibrahim's pull request. Until then, the full final-project app is not complete.
