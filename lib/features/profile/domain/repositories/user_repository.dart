
import '../../../auth/domain/entities/user_entity.dart';

abstract class UserRepository {
  /// Saves a new user profile or updates an existing profile.
  Future<void> saveUserProfile(UserEntity user);

  /// Retrieves a user profile using Firebase UID.
  Future<UserEntity?> getUserProfile(String uid);

  /// Updates specific user profile information.
  Future<void> updateUserProfile(
    String uid,
    Map<String, dynamic> data,
  );
}
