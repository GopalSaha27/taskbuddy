
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;

  UserRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> saveUserProfile(UserEntity user) async {
    final userModel = UserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
      isGuest: user.isGuest,
    );

    await _remoteDataSource.saveUserProfile(userModel);
  }

  @override
  Future<UserEntity?> getUserProfile(String uid) async {
    final userModel = await _remoteDataSource.getUserProfile(uid);
    return userModel;
  }

  @override
  Future<void> updateUserProfile(
    String uid,
    Map<String, dynamic> data,
  ) async {
    await _remoteDataSource.updateUserProfile(uid, data);
  }
}
