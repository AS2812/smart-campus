import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

// Hosted Firebase settings come from firebase.web.json at build time:
//   flutter run --dart-define-from-file=firebase.web.json
const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _appId = String.fromEnvironment('FIREBASE_APP_ID');
const _messagingSenderId = String.fromEnvironment(
  'FIREBASE_MESSAGING_SENDER_ID',
);
const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
const _databaseUrl = String.fromEnvironment('FIREBASE_DATABASE_URL');
const _storageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
const _iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');

const _emulatorHost = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

FirebaseOptions _options() {
  const required = {
    'FIREBASE_API_KEY',
    'FIREBASE_APP_ID',
    'FIREBASE_MESSAGING_SENDER_ID',
    'FIREBASE_PROJECT_ID',
    'FIREBASE_DATABASE_URL',
  };
  const values = {
    'FIREBASE_API_KEY': _apiKey,
    'FIREBASE_APP_ID': _appId,
    'FIREBASE_MESSAGING_SENDER_ID': _messagingSenderId,
    'FIREBASE_PROJECT_ID': _projectId,
    'FIREBASE_AUTH_DOMAIN': _authDomain,
    'FIREBASE_DATABASE_URL': _databaseUrl,
    'FIREBASE_STORAGE_BUCKET': _storageBucket,
  };
  final missing = [
    for (final MapEntry(:key, :value) in values.entries)
      if ((value.isEmpty && required.contains(key)) ||
          value.contains('REPLACE_WITH'))
        key,
  ];
  if (missing.isNotEmpty) {
    throw StateError(
      'Firebase is not configured. Missing: ${missing.join(', ')}. '
      'Check firebase.web.json and run with '
      '--dart-define-from-file=firebase.web.json.',
    );
  }

  String? optional(String value) => value.isEmpty ? null : value;

  return FirebaseOptions(
    apiKey: _apiKey,
    appId: _appId,
    messagingSenderId: _messagingSenderId,
    projectId: _projectId,
    authDomain: optional(_authDomain),
    databaseURL: optional(_databaseUrl),
    storageBucket: optional(_storageBucket),
    iosBundleId: optional(_iosBundleId),
  );
}

/// Starts Firebase and restores the saved sign-in session, if any.
///
/// Firebase Auth keeps the signed-in user between app launches. Mobile
/// platforms do this by default; on the web the session is stored in the
/// browser so it survives page reloads and new tabs.
Future<void> initializeFirebase() async {
  if (_projectId.isNotEmpty) {
    await Firebase.initializeApp(options: _options());
    if (kIsWeb) {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    }
    return;
  }

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    await Firebase.initializeApp();
    return;
  }

  if (!kDebugMode) {
    throw StateError('Provide hosted Firebase settings for a release build.');
  }

  // Local debug fallback for the Firebase Emulator Suite.
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      projectId: 'demo-smart-campus',
      apiKey: 'AIzaSySmartCampusLocalEmulatorOnly00000',
      appId: '1:123456789012:android:0123456789abcdef',
      messagingSenderId: '123456789012',
      databaseURL: 'https://demo-smart-campus-default-rtdb.firebaseio.com',
    ),
  );
  await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8080);
  FirebaseDatabase.instance.useDatabaseEmulator(_emulatorHost, 9000);
  if (kIsWeb) {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  }
}

/// Turns a failed sign-in, registration or sign-out into a message for the
/// student. Unknown errors get a general message instead of raw details.
String authErrorMessage(Object error) {
  if (error is! FirebaseAuthException) {
    return 'Something went wrong. Please try again.';
  }
  return switch (error.code) {
    'invalid-email' => 'Enter a valid email address.',
    'missing-email' => 'Enter your email address.',
    'missing-password' => 'Enter your password.',
    // Newer Firebase projects report a wrong email or password with one code
    // so attackers cannot tell which accounts exist.
    'invalid-credential' ||
    'INVALID_LOGIN_CREDENTIALS' ||
    'wrong-password' ||
    'user-not-found' => 'Incorrect email or password.',
    'user-disabled' =>
      'This account has been disabled. Contact campus IT for help.',
    'email-already-in-use' =>
      'An account already exists for this email. Log in instead.',
    'weak-password' => 'Choose a stronger password of at least 6 characters.',
    'too-many-requests' =>
      'Too many attempts. Wait a few minutes, then try again.',
    'network-request-failed' =>
      'No internet connection. Check your connection and try again.',
    'operation-not-allowed' =>
      'Email sign-in is not enabled for this app. Contact the app team.',
    _ => 'Something went wrong (${error.code}). Please try again.',
  };
}
