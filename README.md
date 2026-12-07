# Smart Campus — App Shell & Firestore Profile

**Ahmed’s contribution** to the Fall 2026 Mobile Computing project. Built with Flutter and Firebase.

This contribution provides the app’s responsive shell and navigation, accessible page layout, and student profile experience backed by Cloud Firestore.

## What I built

### App startup and responsive navigation

- Added the app entry point and coordinated startup for Firebase, the local Hive schedule box, and saved preferences, with a fallback screen if initialization fails.
- Connected the integrated app screens through a four-section navigation flow: Home, Schedule, Campus Info, and Profile.
- Adapted navigation to screen width and text scaling, switching between a bottom navigation bar and a drawer on narrower layouts or with larger text.
- Configured matching light and dark color schemes using the project’s blue seed color.

### Accessible page layout

- Created `PageList`, a reusable layout with a 580-pixel maximum width, safe-area spacing, and scrolling content.
- Used the shared wrapper in the profile and startup flows to keep content usable on small screens and with larger text.

### Firestore student profiles

- Added helpers for a student’s `users/{uid}` Firestore document.
- Created profiles with the required `name`, `email`, `photoUrl`, and server-generated `createdAt` fields.
- Built a live profile view and edit form for the student name and an optional HTTP(S) photo URL.
- Displayed remote photos without Firebase Storage and fell back to the student’s initials when the URL is empty or the image fails to load.
- Added Firestore rules that restrict profile access to the signed-in owner and limit edits to the profile fields.

## Firestore profile shape

```text
users/{uid}
├── name: string
├── email: string
├── photoUrl: string
└── createdAt: timestamp
```

Each profile is keyed by the Firebase Authentication UID. The rules allow a signed-in student to read their own profile, create a valid profile, and update only `name` and `photoUrl`.

## Files in my contribution

| File | Responsibility |
| --- | --- |
| `lib/main.dart` | Startup, app theme, session-aware shell, and responsive navigation |
| `lib/widgets/page_list.dart` | Scrollable, safe-area, width-constrained page layout |
| `lib/services/profile_store.dart` | Per-user Firestore document and profile creation |
| `lib/screens/profile_screen.dart` | Live profile, photo fallback, and profile editing |
| `firestore.rules` | Owner-only profile access and field validation |

The Android, iOS, web, and shared Flutter package files are the project scaffold and integration contract.

## Integration note

This repository snapshot contains Ahmed’s assigned contribution and the shared Flutter scaffold. The full app shell connects to teammate-owned authentication, schedule, announcements, and weather screens, which are not included here. Use the complete integrated project to run the whole Smart Campus app.
