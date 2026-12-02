
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../auth/data/models/user_model.dart';

class UserRemoteDataSource {
  final FirebaseFirestore _firestore;

  UserRemoteDataSource(this._firestore);

  // Creates a new user profile or updates an existing profile.
  Future<void> saveUserProfile(UserModel user) async {
    final userDocument = _firestore.collection('users').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userDocument);

      final userData = <String, dynamic>{
        ...user.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Sets createdAt only when the user document is new.
      if (!snapshot.exists) {
        userData['createdAt'] = FieldValue.serverTimestamp();
      }

      transaction.set(
        userDocument,
        userData,
        SetOptions(merge: true),
      );
    });
  }

  // Retrieves a user's profile from Firestore.
  Future<UserModel?> getUserProfile(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return UserModel.fromFirestore(
      uid: document.id,
      data: document.data()!,
    );
  }

  // Updates selected fields of an existing user profile.
  Future<void> updateUserProfile(
    String uid,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection('users').doc(uid).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
