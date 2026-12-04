import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:my_personal_app/services/auth_service.dart';

class PasswordCheck {
  final bool isEmpty;
  final bool longEnough;
  final bool hasLetter;
  final bool hasNumber;
  const PasswordCheck(
      this.isEmpty, this.longEnough, this.hasLetter, this.hasNumber);

  /// 0 = empty, 1 = weak, 2 = almost, 3 = strong
  int get score => isEmpty
      ? 0
      : (longEnough ? 1 : 0) + (hasLetter ? 1 : 0) + (hasNumber ? 1 : 0);
  bool get ok => longEnough && hasLetter && hasNumber;
}

/// Log in, sign up, Google, password reset, log out, delete account.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthService? service})
      : _service = service ?? AuthService.instance;

  final AuthService _service;

  bool busy = false;
  String? error;

  Stream<User?> get authChanges => _service.changes;
  User? get user => _service.user;
  String get email => _service.user?.email ?? '';
  bool get usesPassword => _service.usesPassword;
  bool get emailVerified => _service.user?.emailVerified ?? false;

  // ------------------------------------------------------------ validation

  static bool isValidEmail(String v) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v.trim());

  static PasswordCheck checkPassword(String pw) {
    return PasswordCheck(
      pw.isEmpty,
      pw.length >= 8,
      RegExp(r'[A-Za-z]').hasMatch(pw),
      RegExp(r'[0-9]').hasMatch(pw),
    );
  }

  // ---------------------------------------------------------------- actions

  Future<bool> _run(Future<void> Function() job) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await job();
      return true;
    } catch (e) {
      error = friendlyError(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String buddy,
  }) =>
      _run(() => _service.signUp(
          name: name, email: email, password: password, buddy: buddy));

  Future<bool> logIn(String email, String password) =>
      _run(() => _service.logIn(email, password));

  Future<bool> continueWithGoogle(
          {String buddy = 'nestie', bool consented = false}) =>
      _run(() =>
          _service.continueWithGoogle(buddy: buddy, consented: consented));

  Future<bool> sendPasswordReset(String email) =>
      _run(() => _service.sendPasswordReset(email));

  Future<bool> resendVerification() => _run(_service.resendVerification);

  Future<bool> logOut() => _run(_service.logOut);

  Future<bool> deleteAccount({String? password}) =>
      _run(() => _service.deleteAccount(password: password));
}
