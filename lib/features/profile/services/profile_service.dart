import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:burgerking/shared/models/user_model.dart';

class ProfileService {
  bool get _hasFirebase => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  final String _collection = 'users';

  /// Get user profile – falls back to SharedPreferences when Firebase is missing
  Future<UserModel?> getUserProfile(String uid) async {
    if (_hasFirebase) {
      try {
        final doc = await _firestore.collection(_collection).doc(uid).get();
        if (doc.exists) {
          return UserModel.fromFirestore(doc);
        }
      } catch (e) {
        debugPrint('ProfileService.getUserProfile Firestore error: $e');
      }
    }

    // Fallback: read from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('profile_name_$uid');
    final email = prefs.getString('profile_email_$uid');
    if (name == null && email == null) return null;

    return UserModel(
      uid: uid,
      email: email ?? '',
      displayName: name ?? '',
      phone: prefs.getString('profile_phone_$uid'),
      address: prefs.getString('profile_address_$uid'),
      createdAt: DateTime.now(),
    );
  }

  /// Update user profile fields – persists to Firestore + SharedPreferences
  Future<void> updateProfile(String uid, {
    String? displayName,
    String? phone,
    String? address,
    String? photoUrl,
  }) async {
    // Always persist locally so edits survive even without Firestore
    final prefs = await SharedPreferences.getInstance();
    if (displayName != null) await prefs.setString('profile_name_$uid', displayName);
    if (phone != null) await prefs.setString('profile_phone_$uid', phone);
    if (address != null) await prefs.setString('profile_address_$uid', address);

    // Try Firestore too
    if (_hasFirebase) {
      try {
        final updates = <String, dynamic>{};
        if (displayName != null) updates['displayName'] = displayName;
        if (phone != null) updates['phone'] = phone;
        if (address != null) updates['address'] = address;
        if (photoUrl != null) updates['photoUrl'] = photoUrl;

        if (updates.isNotEmpty) {
          await _firestore.collection(_collection).doc(uid).update(updates);
        }
      } catch (e) {
        debugPrint('ProfileService.updateProfile Firestore error (saved locally): $e');
        // Don't rethrow – local save succeeded
      }
    }
  }

  /// Get all registered users (for admin panel)
  Future<List<UserModel>> getAllUsers() async {
    if (_hasFirebase) {
      try {
        final snapshot = await _firestore.collection(_collection).get();
        return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
      } catch (e) {
        debugPrint('ProfileService.getAllUsers Firestore error: $e');
      }
    }

    // Fallback: Return a sample/current list of local users
    final prefs = await SharedPreferences.getInstance();
    final List<UserModel> list = [];
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith('profile_name_')) {
        final uid = key.substring('profile_name_'.length);
        final email = prefs.getString('profile_email_$uid') ?? '';
        final name = prefs.getString('profile_name_$uid') ?? '';
        final phone = prefs.getString('profile_phone_$uid');
        final address = prefs.getString('profile_address_$uid');
        final role = prefs.getString('profile_role_$uid') ?? 'user';
        final photoUrl = prefs.getString('profile_photo_$uid');
        list.add(UserModel(
          uid: uid,
          email: email,
          displayName: name,
          phone: phone,
          address: address,
          role: role,
          photoUrl: photoUrl,
          createdAt: DateTime.now(),
        ));
      }
    }
    // Make sure we have at least our default offline users if list is empty
    if (list.isEmpty) {
      list.add(UserModel(
        uid: 'admin_uid',
        email: 'admin123@gmail.com',
        displayName: 'BK Admin',
        role: 'admin',
        createdAt: DateTime.now(),
      ));
      list.add(UserModel(
        uid: 'user_uid',
        email: 'user@gmail.com',
        displayName: 'Usuario Regular',
        role: 'user',
        createdAt: DateTime.now(),
      ));
    }
    return list;
  }

  /// Change user role
  Future<void> updateUserRole(String uid, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_role_$uid', role);

    if (_hasFirebase) {
      try {
        await _firestore.collection(_collection).doc(uid).update({'role': role});
      } catch (e) {
        debugPrint('ProfileService.updateUserRole Firestore error: $e');
      }
    }
  }

  /// Delete a user
  Future<void> deleteUser(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_name_$uid');
    await prefs.remove('profile_email_$uid');
    await prefs.remove('profile_phone_$uid');
    await prefs.remove('profile_address_$uid');
    await prefs.remove('profile_role_$uid');
    await prefs.remove('profile_photo_$uid');

    if (_hasFirebase) {
      try {
        await _firestore.collection(_collection).doc(uid).delete();
      } catch (e) {
        debugPrint('ProfileService.deleteUser Firestore error: $e');
      }
    }
  }
}
