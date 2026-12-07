# Smart Campus

**Flutter + Firebase | Fall 2026 Mobile Computing Project**

Smart Campus brings the campus experience into one mobile app. This repository contains the completed contributions from **Ahmed Shaker** and **Ismail Hesham**, plus the shared Flutter platform scaffold.

## Team status

| Contributor | Student ID | Status | Contribution |
| --- | --- | --- | --- |
| **Ahmed Shaker** | `23010069` | Complete | Accessible app shell, responsive navigation, and Firestore student profiles |
| **Ismail Hesham** | `23011024` | Complete | Live campus announcements and Alexandria weather |

**Still waiting on:** Forat Hatem and Ahmed Mohamed Ibrahim.

Their pending project sections are not included in this snapshot. The integrated app needs those remaining modules before it can run as a complete project.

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

## Contribution files

| Contributor | Files |
| --- | --- |
| Ahmed Shaker | `lib/main.dart`, `lib/widgets/page_list.dart`, `lib/services/profile_store.dart`, `lib/screens/profile_screen.dart`, `firestore.rules` |
| Ismail Hesham | `lib/models/announcement.dart`, `lib/models/weather.dart`, `lib/screens/home_screen.dart`, `lib/screens/campus_info_screen.dart`, `lib/services/weather_service.dart`, `database.rules.json` |

## Data and access

**Firestore profile:** `users/{uid}` is keyed to the signed-in student's Firebase UID. Each profile stores a name, email, optional photo URL, and creation timestamp. Rules allow students to read their own profile and restrict edits to the name and photo URL.

**Realtime announcements:** Each `announcements/{id}` entry has a string `title`, string `body`, and numeric `timestamp` in Unix milliseconds. The app reads announcements for signed-in users; client-side writes are disabled by the database rules.

**Weather:** The Campus Info screen requests current conditions for Alexandria from Open-Meteo and parses the response into the `Weather` model. The request has a timeout, and the screen offers a retry after network errors.

## Integration status

This is a contribution snapshot, not a standalone build. `main.dart` connects the completed Ahmed and Ismail screens with the remaining team modules. Authentication, schedule, and Firebase setup files are intentionally pending with the teammates listed above. Once those sections are integrated, the full Flutter app can be built and run.

The repository includes the shared Flutter package configuration and Android, iOS, and web scaffolding needed by the integrated project.
