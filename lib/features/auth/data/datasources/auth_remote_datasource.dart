
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';

class AuthRemoteDataSource {
  // Firebase Authentication instance.
  final FirebaseAuth _firebaseAuth;

  // Constructor with dependency injection.
  AuthRemoteDataSource(this._firebaseAuth);

  // Initializes Google Sign-In only once.
  static final Future<void> _googleSignInInitialization =
      GoogleSignIn.instance.initialize();

  // Converts Firebase User into our application UserModel.
  UserModel _mapFirebaseUser(User user) {
    return UserModel.fromFirebase(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      isGuest: user.isAnonymous,
    );
  }

  // Listens to authentication state changes.
  Stream<UserModel?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map((user) {
      if (user == null) {
        return null;
      }

      return _mapFirebaseUser(user);
    });
  }

  // Registers a new user using name, email and password.
  Future<UserModel> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    // Creates a new Firebase Authentication account.
    final credential =
        await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Gets the newly created Firebase user.
    final user = credential.user!;

    // Saves the user's display name in Firebase.
    await user.updateDisplayName(displayName.trim());

    // Reloads the user to get the updated profile information.
    await user.reload();

    // Gets the refreshed Firebase user.
    final updatedUser = _firebaseAuth.currentUser!;

    // Converts Firebase User into our UserModel.
    return _mapFirebaseUser(updatedUser);
  }

  // Signs in an existing user using email and password.
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return _mapFirebaseUser(credential.user!);
  }

  // Signs in using a Google account.
  Future<UserModel> signInWithGoogle() async {
    // Waits for Google Sign-In initialization.
    await _googleSignInInitialization;

    // Opens Google account selection.
    final googleUser = await GoogleSignIn.instance.authenticate();

    // Gets Google authentication information.
    final googleAuth = googleUser.authentication;

    // Creates Firebase credential using Google ID token.
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    // Signs in to Firebase using Google credential.
    final userCredential =
        await _firebaseAuth.signInWithCredential(credential);

    // Converts Firebase User into our UserModel.
    return _mapFirebaseUser(userCredential.user!);
  }

  // Creates an anonymous guest account.
  Future<UserModel> signInAsGuest() async {
    final credential = await _firebaseAuth.signInAnonymously();

    return _mapFirebaseUser(credential.user!);
  }

  // Returns the currently authenticated user, if available.
  UserModel? getCurrentUser() {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      return null;
    }

    return _mapFirebaseUser(user);
  }

  // Signs out the current user.
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
