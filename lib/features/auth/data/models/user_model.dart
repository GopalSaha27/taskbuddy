
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  // Constructor for creating a UserModel object.
  const UserModel({
    required super.uid,
    super.email,
    super.displayName,
    super.photoUrl,
    required super.isGuest,
  });

  // Creates a UserModel from Firebase Authentication data.
  factory UserModel.fromFirebase({
    required String uid,
    String? email,
    String? displayName,
    String? photoUrl,
    required bool isGuest,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      isGuest: isGuest,
    );
  }

  // Creates a UserModel from Cloud Firestore data.
  factory UserModel.fromFirestore({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    return UserModel(
      uid: uid,
      email: data['email'] as String?,
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      isGuest: data['isGuest'] as bool? ?? false,
    );
  }

  // Converts UserModel into a Firestore-compatible Map.
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'isGuest': isGuest,
    };
  }
}
