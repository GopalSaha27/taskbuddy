
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../profile/domain/repositories/user_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  // Firebase Authentication data source.
  final AuthRemoteDataSource _remoteDataSource;

  // Firestore User Profile repository.
  final UserRepository _userRepository;

  // Receives both dependencies through dependency injection.
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._userRepository,
  );

  @override
  Stream<UserEntity?> authStateChanges() {
    return _remoteDataSource.authStateChanges();
  }

  // Registers a new user and saves their Firestore profile.
  @override
  Future<UserEntity> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final user = await _remoteDataSource.registerWithEmail(
      displayName: displayName,
      email: email,
      password: password,
    );

    await _userRepository.saveUserProfile(user);

    return user;
  }

  // Signs in an existing user and updates their Firestore profile.
  @override
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _remoteDataSource.signInWithEmail(
      email: email,
      password: password,
    );

    await _userRepository.saveUserProfile(user);

    return user;
  }

  // Signs in with Google and saves the Firestore profile.
  @override
  Future<UserEntity> signInWithGoogle() async {
    final user = await _remoteDataSource.signInWithGoogle();

    await _userRepository.saveUserProfile(user);

    return user;
  }

  // Signs in as a guest and saves the Firestore profile.
  @override
  Future<UserEntity> signInAsGuest() async {
    final user = await _remoteDataSource.signInAsGuest();

    await _userRepository.saveUserProfile(user);

    return user;
  }

  @override
  UserEntity? getCurrentUser() {
    return _remoteDataSource.getCurrentUser();
  }

  @override
  Future<void> signOut() async {
    await _remoteDataSource.signOut();
  }
}
