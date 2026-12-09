# Smart Campus

**Flutter + Firebase | Fall 2026 Mobile Computing Project**

Smart Campus brings campus services and live information into one mobile app. This public repository tracks completed work through each student's own commits and pull requests.

## Team progress

| Contributor | Student ID | Section | Status |
| --- | --- | --- | --- |
| **Ahmed Shaker** | `23010069` | App shell, accessible navigation, Firestore profiles | Complete on `main` |
| **Ismail Hesham** | `23011024` | Live announcements, Alexandria weather | Complete on `main` |
| **Forat Hatem** | `23010037` | Firebase setup, email/password authentication | Awaiting his pull request |
| **Ahmed Mohamed Ibrahim** | — | Offline class schedule | Awaiting his pull request |

Forat Hatem's Firebase/authentication files and Ahmed Mohamed Ibrahim's schedule files are intentionally absent from `main` until they submit their work through their own GitHub accounts. No collaborator access is required to contribute to this public repository; contributors can fork it and open pull requests for review.

## Ahmed Shaker — App shell and Firestore profile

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

## Files currently on `main`

| Contributor | Files |
| --- | --- |
| Ahmed Shaker | `lib/main.dart`, `lib/widgets/page_list.dart`, `lib/services/profile_store.dart`, `lib/screens/profile_screen.dart`, `firestore.rules` |
| Ismail Hesham | `lib/models/announcement.dart`, `lib/models/weather.dart`, `lib/screens/home_screen.dart`, `lib/screens/campus_info_screen.dart`, `lib/services/weather_service.dart`, `database.rules.json` |

The Android, iOS, and web directories are shared Flutter platform scaffolding. The remaining team sections will be added from their authors' pull requests after review.

## Data contracts

**Firestore profile:** `users/{uid}` is keyed by the signed-in Firebase UID and stores a name, email, optional photo URL, and creation timestamp. Rules restrict students to their own profile.

**Realtime announcement:** `announcements/{id}` contains a string `title`, string `body`, and numeric Unix-millisecond `timestamp`. Database rules allow signed-in reads and disable client writes.

**Weather:** The Campus Info view requests current Alexandria conditions from Open-Meteo and offers a retry if the request fails.

## Integration status

The `main.dart` shell expects the pending authentication setup and offline schedule modules to complete the full app integration. Until those pull requests are submitted and merged, this repository snapshot is not a standalone full-app build.
