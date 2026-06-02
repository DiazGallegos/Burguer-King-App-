import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:burgerking/shared/models/user_model.dart';

class AuthService {
  FirebaseAuth get _auth {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase no está configurado para esta plataforma.');
    }
    return FirebaseAuth.instance;
  }

  FirebaseFirestore get _firestore {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase no está configurado para esta plataforma.');
    }
    return FirebaseFirestore.instance;
  }

  bool get isFirebaseInitialized => Firebase.apps.isNotEmpty;

  /// Current Firebase user
  User? get currentUser => isFirebaseInitialized ? _auth.currentUser : null;

  /// Auth state stream
  Stream<User?> get authStateChanges => isFirebaseInitialized 
      ? _auth.authStateChanges() 
      : const Stream<User?>.empty();

  /// Register with email & password, then create Firestore profile
  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (Firebase.apps.isEmpty) {
      final userModel = UserModel(
        uid: 'offline_user_${DateTime.now().millisecondsSinceEpoch}',
        email: email.trim(),
        displayName: displayName.trim(),
        createdAt: DateTime.now(),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('offline_user_uid', userModel.uid);
      await prefs.setString('offline_user_email', userModel.email);
      await prefs.setString('offline_user_name', userModel.displayName);
      return userModel;
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;
    try {
      await user.updateDisplayName(displayName.trim());
    } catch (e) {
      debugPrint('Error actualizando el nombre: $e');
    }

    final userModel = UserModel(
      uid: user.uid,
      email: email.trim(),
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
    );

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(userModel.toFirestore());
    } catch (e) {
      debugPrint('Firestore write error (check rules): $e');
    }

    return userModel;
  }

  /// Login with email & password
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    if (Firebase.apps.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString('offline_user_name');
      final savedUid = prefs.getString('offline_user_uid');
      
      final userModel = UserModel(
        uid: savedUid ?? 'offline_user_${DateTime.now().millisecondsSinceEpoch}',
        email: email.trim(),
        displayName: savedName ?? 'Invitado BK',
        createdAt: DateTime.now(),
      );
      
      await prefs.setString('offline_user_uid', userModel.uid);
      await prefs.setString('offline_user_email', userModel.email);
      await prefs.setString('offline_user_name', userModel.displayName);
      return userModel;
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final doc =
          await _firestore.collection('users').doc(credential.user!.uid).get();

      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
    } catch (e) {
      debugPrint('Firestore read error (check rules): $e');
    }

    // If Firestore doc doesn't exist (edge case/rules locked), create one locally/fallback
    final user = credential.user!;
    final userModel = UserModel(
      uid: user.uid,
      email: user.email ?? email.trim(),
      displayName: user.displayName ?? '',
      createdAt: DateTime.now(),
    );
    
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(userModel.toFirestore());
    } catch (e) {
      debugPrint('Firestore write error in login fallback: $e');
    }
    
    return userModel;
  }

  /// Send password reset email
  Future<void> resetPassword(String email) async {
    if (Firebase.apps.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Sign out
  Future<void> logout() async {
    if (Firebase.apps.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('offline_user_uid');
      await prefs.remove('offline_user_email');
      await prefs.remove('offline_user_name');
      return;
    }
    await _auth.signOut();
  }

  /// Get user profile from Firestore
  Future<UserModel?> getUserProfile(String uid) async {
    if (Firebase.apps.isEmpty) {
      return null;
    }
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    return null;
  }
}
