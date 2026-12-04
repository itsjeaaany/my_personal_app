import 'package:firebase_auth/firebase_auth.dart';

import 'db_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get user => _auth.currentUser;
  Stream<User?> get changes => _auth.authStateChanges();

  /// True when the account uses email + password (not Google).
  bool get usesPassword =>
      user?.providerData.any((p) => p.providerId == 'password') ?? false;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String buddy,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final u = cred.user!;
    await DbService.instance.createProfile(u, name: name, buddy: buddy);
    await u.updateDisplayName(name.trim());
    await u.sendEmailVerification();
  }

  Future<void> logIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  /// Google sign-in through Firebase. Needs the Google provider turned on
  /// in Firebase Authentication and your SHA-1 key added in Project settings.
  ///
  /// [consented] is true when the user already agreed on the Privacy
  /// consent screen (Sign up). From the Log in screen it is false: a new
  /// user then sees the consent screen before their profile is made.
  Future<void> continueWithGoogle(
      {String buddy = 'nestie', bool consented = false}) async {
    final cred = await _auth.signInWithProvider(GoogleAuthProvider());
    if (consented) {
      await DbService.instance.ensureProfile(cred.user!, buddy: buddy);
    }
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> resendVerification() async => user?.sendEmailVerification();

  Future<void> logOut() => _auth.signOut();

  /// Asks Firebase to confirm it's really the user, then deletes everything.
  Future<void> deleteAccount({String? password}) async {
    final u = user;
    if (u == null) return;
    if (usesPassword) {
      final cred = EmailAuthProvider.credential(
          email: u.email ?? '', password: password ?? '');
      await u.reauthenticateWithCredential(cred);
    } else {
      await u.reauthenticateWithProvider(GoogleAuthProvider());
    }
    await DbService.instance.deleteAllMyData();
    await u.delete();
  }
}

/// Friendly messages for Firebase errors.
String friendlyError(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email doesn\'t look right. Check it and try again.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password. Try again or reset your password.';
      case 'email-already-in-use':
        return 'An account already uses this email. Try logging in instead.';
      case 'weak-password':
        return 'Choose a stronger password (at least 8 characters, a letter and a number).';
      case 'network-request-failed':
        return 'No internet connection. Check your Wi-Fi or data.';
      case 'too-many-requests':
        return 'Too many tries. Please wait a few minutes and try again.';
      case 'requires-recent-login':
        return 'For your safety, please log out and log in again first.';
      case 'user-disabled':
        return 'This account has been turned off.';
      case 'web-context-canceled':
      case 'canceled':
        return 'Sign-in was cancelled.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }
  if (e is FirebaseException) {
    if (e.code == 'permission-denied') {
      return 'You don\'t have access to this. Check your Firestore rules.';
    }
    if (e.code == 'unavailable') {
      return 'Can\'t reach the server. Your changes will sync when you\'re back online.';
    }
    return e.message ?? 'Something went wrong. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}
