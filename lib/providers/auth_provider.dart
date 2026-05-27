import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  StreamSubscription<User?>? _sub;
  User? firebaseUser;
  AppUserModel? appUser;
  bool loading = true;
  String? error;

  AuthProvider() {
    _sub = _service.authStateChanges.listen((user) async {
      firebaseUser = user;
      appUser = user == null ? null : await _service.fetchUserProfile(user.uid);
      loading = false;
      notifyListeners();
    });
  }

  Future<void> login(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      appUser = await _service.signIn(email, password);
      firebaseUser = _service.currentUser;
      if (appUser == null || appUser!.role.isEmpty) {
        error = 'Your login exists, but no ERP role is linked yet. Ask admin to add your role document.';
      }
    } on FirebaseAuthException catch (e) {
      error = _friendlyAuthError(e);
    } catch (e) {
      error = _friendlyGenericError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signup(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      appUser = await _service.signUpAndLink(email, password);
      firebaseUser = _service.currentUser;
    } on FirebaseAuthException catch (e) {
      error = _friendlyAuthError(e);
    } catch (e) {
      error = _friendlyGenericError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordReset(String email) => _service.sendPasswordReset(email);
  Future<void> logout() => _service.signOut();

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'profile-not-found':
        return 'No admin-created ERP profile was found for this email. Ask admin to add your student/employee/corporate profile first, then create your account again.';
      case 'email-already-in-use':
        return 'An account already exists for this email. Use Login instead, or reset the password.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Use a stronger password with at least 6 characters.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'user-not-found':
        return 'No login account exists for this email yet. Use Create account first.';
      case 'permission-denied':
        return 'Firestore blocked this action. Make sure the latest Firestore rules are deployed.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  String _friendlyGenericError(Object e) {
    final text = e.toString();
    if (text.contains('permission-denied')) return 'Firestore blocked this action. Make sure the latest Firestore rules are deployed.';
    if (text.contains('network')) return 'Network error. Check your internet connection and try again.';
    return text.replaceFirst('Exception: ', '');
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
