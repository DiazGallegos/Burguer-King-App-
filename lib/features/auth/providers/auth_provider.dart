import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:burgerking/features/auth/services/auth_service.dart';
import 'package:burgerking/shared/models/user_model.dart';
import 'package:burgerking/core/utils/helpers.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  StreamSubscription<User?>? _authSub;

  // ── Getters ────────────────────────────────────────────────────────
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  // ── Init (call once from main) ─────────────────────────────────────
  Future<void> init() async {
    if (Firebase.apps.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('offline_user_uid');
      final email = prefs.getString('offline_user_email');
      final name = prefs.getString('offline_user_name');
      if (uid != null && email != null && name != null) {
        _user = UserModel(
          uid: uid,
          email: email,
          displayName: name,
          createdAt: DateTime.now(),
        );
      }
      _isInitialized = true;
      notifyListeners();
    } else {
      _authSub = _authService.authStateChanges.listen(_onAuthChanged);
    }
  }

  Future<void> _onAuthChanged(User? firebaseUser) async {
    if (firebaseUser != null) {
      // If we already have a user with the same uid (e.g. from login()),
      // don't overwrite it — the login flow already read the full profile
      // including role from Firestore.
      if (_user != null && _user!.uid == firebaseUser.uid) {
        _isInitialized = true;
        notifyListeners();
        return;
      }

      try {
        _user = await _authService.getUserProfile(firebaseUser.uid);
      } catch (e) {
        debugPrint('Firestore read error in auth stream listener: $e');
      }
      // If profile not in Firestore or failed to read (rules locked), create a minimal one
      _user ??= UserModel(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: firebaseUser.displayName ?? '',
        createdAt: DateTime.now(),
      );
    } else {
      _user = null;
    }
    _isInitialized = true;
    notifyListeners();
  }

  // ── Login ──────────────────────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      _user = await _authService.login(email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(Helpers.firebaseAuthError(e.code));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Ocurrió un error inesperado.');
      _setLoading(false);
      return false;
    }
  }

  // ── Register ───────────────────────────────────────────────────────
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      _user = await _authService.register(
        email: email,
        password: password,
        displayName: displayName,
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(Helpers.firebaseAuthError(e.code));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Ocurrió un error inesperado.');
      _setLoading(false);
      return false;
    }
  }

  // ── Reset Password ─────────────────────────────────────────────────
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.resetPassword(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(Helpers.firebaseAuthError(e.code));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Ocurrió un error inesperado.');
      _setLoading(false);
      return false;
    }
  }

  void updateLocalUser(UserModel updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }

  // ── Logout ─────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────────────
  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
