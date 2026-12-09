# Smart Campus

**Flutter + Firebase | Fall 2026 Mobile Computing Project**

Smart Campus brings the campus experience into one mobile app. This repository contains the completed contributions from **Ahmed Shaker**, **Ismail Hesham**, and **Forat Hatem**, plus the shared Flutter platform scaffold.

## Team progress

| Contributor | Student ID | Section | Status |
| --- | --- | --- | --- |
| **Ahmed Shaker** | `23010069` | Complete | Accessible app shell, responsive navigation, and Firestore student profiles |
| **Ismail Hesham** | `23011024` | Complete | Live campus announcements and Alexandria weather |
| **Forat Hatem** | — | Complete | Firebase setup and email/password authentication |

**Still waiting on:** Ahmed Mohamed Ibrahim.

The pending schedule section is not included in this snapshot. The integrated app needs those remaining modules before it can run as a complete project.

- Coordinates app startup and provides a fallback screen if initialization fails.
- Connects the app sections through responsive navigation, switching between a bottom bar and drawer as space and text size require.
- Provides `PageList`, a safe-area, scrollable layout with a 580-pixel maximum width.
- Creates each student's Firestore document at `users/{uid}` with `name`, `email`, `photoUrl`, and server-generated `createdAt` fields.
- Streams the signed-in student's profile and supports editing the name and photo URL. Empty or failed image URLs fall back to initials; profile images load directly from their URL without Firebase Storage.
- Adds Firestore rules that restrict access to the document owner and limit profile updates to `name` and `photoUrl`.

## Ismail Hesham — Live announcements and weather

- Parses announcement records and streams `/announcements` from Firebase Realtime Database ordered by timestamp.
- Displays announcements with loading, empty, and error states. Signed-in users can read the live feed; client writes are disabled by the database rules.
- Fetches and parses current Open-Meteo conditions for **Alexandria, Egypt** (`31.2001, 29.9187`).
- Shows temperature, humidity, and wind speed, with loading feedback, an offline message, and a retry action.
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

The Android, iOS, and web directories are shared Flutter platform scaffolding. The remaining team sections will be added from their authors' pull requests after review.

**Authentication:** Students register and log in with Firebase Auth email and password. The signed-in session is kept between launches, and logging out from the Profile screen returns to the login screen.

**Firestore profile:** `users/{uid}` is keyed to the signed-in student's Firebase UID. Each profile stores a name, email, optional photo URL, and creation timestamp. Rules allow students to read their own profile and restrict edits to the name and photo URL.

**Firestore profile:** `users/{uid}` is keyed by the signed-in Firebase UID and stores a name, email, optional photo URL, and creation timestamp. Rules restrict students to their own profile.

**Realtime announcement:** `announcements/{id}` contains a string `title`, string `body`, and numeric Unix-millisecond `timestamp`. Database rules allow signed-in reads and disable client writes.

**Weather:** The Campus Info view requests current Alexandria conditions from Open-Meteo and offers a retry if the request fails.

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
## Integration status

The `main.dart` shell expects the pending authentication setup and offline schedule modules to complete the full app integration. Until those pull requests are submitted and merged, this repository snapshot is not a standalone full-app build.
