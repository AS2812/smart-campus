import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

DocumentReference<Map<String, dynamic>> profileDocument(User user) {
  return FirebaseFirestore.instance.collection('users').doc(user.uid);
}

Future<void> createProfile(User user, String name, String photoUrl) {
  return profileDocument(user)
      .set({
        'name': name,
        'email': user.email!,
        'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      })
      .timeout(const Duration(seconds: 15));
}
