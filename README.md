# Smart Campus

**Flutter + Firebase | Fall 2026 Mobile Computing Project**

Smart Campus brings the campus experience into one mobile app. This repository contains the completed contributions from **Ahmed Shaker**, **Ismail Hesham**, and **Forat Hatem**, plus the shared Flutter platform scaffold.

## Team status

| Contributor | Student ID | Status | Contribution |
| --- | --- | --- | --- |
| **Ahmed Shaker** | `23010069` | Complete | Accessible app shell, responsive navigation, and Firestore student profiles |
| **Ismail Hesham** | `23011024` | Complete | Live campus announcements and Alexandria weather |
| **Forat Hatem** | — | Complete | Firebase setup and email/password authentication |

**Still waiting on:** Ahmed Mohamed Ibrahim.

The pending schedule section is not included in this snapshot. The integrated app needs those remaining modules before it can run as a complete project.

## Completed work

### Ahmed Shaker — App shell and Firestore profile

- Coordinated app startup and added a clear fallback screen if startup initialization fails.
- Connected Home, Schedule, Campus Info, and Profile through responsive navigation. The app uses a bottom navigation bar on wider layouts and a drawer when space or larger text calls for it.
- Added `PageList`, a scrollable safe-area layout with a 580-pixel maximum width to keep screens readable on phones and with larger text.
- Created per-student Firestore profiles at `users/{uid}` with `name`, `email`, `photoUrl`, and server-generated `createdAt` fields.
- Built a live profile screen with name and photo URL editing. Remote photos use a circular image; empty or unavailable URLs fall back to the student's initials. Photos are not uploaded to Firebase Storage.
- Added owner-scoped Firestore rules that validate profile data and limit profile edits to the name and photo URL.

### Ismail Hesham — Live announcements and weather

- Added a typed announcement model and a live Realtime Database stream ordered by timestamp.
- Built the Home announcements list with loading, empty, and error states. Updates to the `announcements` data appear while the screen is open.
- Added Realtime Database rules that allow signed-in users to read announcements and keep client writes disabled.
- Added a typed weather model and Open-Meteo REST service for **Alexandria, Egypt** using coordinates `31.2001, 29.9187`.
- Built the Campus Info weather view with loading feedback, temperature, humidity, wind speed, a clear offline error, and a retry button.
- Ismail's contribution was submitted and merged through [pull request #2](https://github.com/AS2812/smart-campus/pull/2).

### Forat Hatem — Firebase setup and authentication

- Added `initializeFirebase()`, which starts Firebase from build-time settings and stops with a clear message naming any missing or placeholder value.
- Built the login and registration screen for email and password. Registration asks for full name, email, password, and password confirmation, and creates the student's Firestore profile.
- Checks input before sending it: empty fields, email format, a 6-character minimum password, and matching passwords. The screen shows a loading indicator, a show/hide password button, and supports password-manager autofill.
- Turns Firebase Auth error codes into clear messages, such as incorrect email or password, email already in use, weak password, disabled account, too many attempts, and no internet. A wrong email and a wrong password get the same message so the form does not reveal which accounts exist. Errors are announced to screen readers.
- Keeps students signed in between launches. Mobile platforms do this by default; on the web the session is stored in the browser so it survives reloads.
- Added `firebase.json` to deploy the Firestore and Realtime Database rules and run the Auth, Firestore, and Realtime Database emulators locally.

## Contribution files

| Contributor | Files |
| --- | --- |
| Ahmed Shaker | `lib/main.dart`, `lib/widgets/page_list.dart`, `lib/services/profile_store.dart`, `lib/screens/profile_screen.dart`, `firestore.rules` |
| Ismail Hesham | `lib/models/announcement.dart`, `lib/models/weather.dart`, `lib/screens/home_screen.dart`, `lib/screens/campus_info_screen.dart`, `lib/services/weather_service.dart`, `database.rules.json` |
| Forat Hatem | `lib/services/firebase_setup.dart`, `lib/screens/auth_screen.dart`, `firebase.json`, `.env.example` |

## Data and access

**Authentication:** Students register and log in with Firebase Auth email and password. The signed-in session is kept between launches, and logging out from the Profile screen returns to the login screen.

**Firestore profile:** `users/{uid}` is keyed to the signed-in student's Firebase UID. Each profile stores a name, email, optional photo URL, and creation timestamp. Rules allow students to read their own profile and restrict edits to the name and photo URL.

**Realtime announcements:** Each `announcements/{id}` entry has a string `title`, string `body`, and numeric `timestamp` in Unix milliseconds. The app reads announcements for signed-in users; client-side writes are disabled by the database rules.

**Weather:** The Campus Info screen requests current conditions for Alexandria from Open-Meteo and parses the response into the `Weather` model. The request has a timeout, and the screen offers a retry after network errors.

## Integration status

This is a contribution snapshot, not a standalone build. `main.dart` connects the completed Ahmed and Ismail screens with the remaining team modules. The schedule files are intentionally pending with the teammate listed above. Once that section is integrated, the full Flutter app can be built and run.

The repository includes the shared Flutter package configuration and Android, iOS, and web scaffolding needed by the integrated project.

## Firebase configuration

The app reads its Firebase project settings at build time.

1. Copy `.env.example` to `.env`. Git ignores `.env`, so your keys stay on your machine.
2. In the Firebase console, open **Project settings → Your apps** and copy the web app's config values into `.env`.
3. Under **Authentication → Sign-in method**, enable **Email/Password**.
4. Run the web app:

   ```sh
   flutter run -d chrome --dart-define-from-file=.env
   ```

Android and iOS use the same keys but need that platform's `FIREBASE_API_KEY` and `FIREBASE_APP_ID` (and `FIREBASE_IOS_BUNDLE_ID` on iOS). Put them in a second file such as `.env.android`, which git also ignores, and pass that file instead.

To test without a real project, start the emulators with `firebase emulators:start --project demo-smart-campus` and set `USE_FIREBASE_EMULATORS=true` in `.env`. The other values are still required, but with the emulators any non-placeholder values work, as long as `FIREBASE_PROJECT_ID` is `demo-smart-campus`.
