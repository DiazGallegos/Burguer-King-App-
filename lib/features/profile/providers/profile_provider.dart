import 'package:flutter/material.dart';
import 'package:burgerking/features/profile/services/profile_service.dart';
import 'package:burgerking/shared/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();

  UserModel? _profile;
  bool _isLoading = false;
  bool _isDarkMode = false;
  String? _errorMessage;

  // ── Getters ────────────────────────────────────────────────────────
  UserModel? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  String? get errorMessage => _errorMessage;

  // ── Init (load saved theme preference) ─────────────────────────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    notifyListeners();
  }

  // ── Load Profile ───────────────────────────────────────────────────
  Future<void> loadProfile(String uid) async {
    _isLoading = true;
    notifyListeners();

    try {
      _profile = await _profileService.getUserProfile(uid);
    } catch (e) {
      _errorMessage = 'Error al cargar perfil: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Update Profile ─────────────────────────────────────────────────
  Future<bool> updateProfile(String uid, {
    String? displayName,
    String? phone,
    String? address,
    String? photoUrl,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _profileService.updateProfile(
        uid,
        displayName: displayName,
        phone: phone,
        address: address,
        photoUrl: photoUrl,
      );
      // Refresh local profile
      _profile = _profile?.copyWith(
        displayName: displayName ?? _profile!.displayName,
        phone: phone ?? _profile!.phone,
        address: address ?? _profile!.address,
        photoUrl: photoUrl ?? _profile!.photoUrl,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al actualizar perfil: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Toggle Dark Mode ───────────────────────────────────────────────
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
    notifyListeners();
  }

  // ── Set Profile from Auth ──────────────────────────────────────────
  void setProfile(UserModel? user) {
    _profile = user;
    notifyListeners();
  }

  void clearProfile() {
    _profile = null;
    notifyListeners();
  }

  void clearState() {
    _profile = null;
    _isLoading = false;
    _errorMessage = null;
    _allUsers = [];
    notifyListeners();
  }

  // ── Admin Operations ───────────────────────────────────────────────
  List<UserModel> _allUsers = [];
  List<UserModel> get allUsers => _allUsers;

  Future<void> loadAllUsersAdmin() async {
    _isLoading = true;
    _errorMessage = null;
    _allUsers = [];
    notifyListeners();

    try {
      _allUsers = await _profileService.getAllUsers();
    } catch (e) {
      _errorMessage = 'Error al cargar usuarios: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateUserRoleAdmin(String uid, String newRole) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _profileService.updateUserRole(uid, newRole);
      final index = _allUsers.indexWhere((u) => u.uid == uid);
      if (index != -1) {
        _allUsers[index] = _allUsers[index].copyWith(role: newRole);
      }
      if (_profile?.uid == uid) {
        _profile = _profile?.copyWith(role: newRole);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al cambiar rol del usuario: $e';
      
      // Local fallback
      final index = _allUsers.indexWhere((u) => u.uid == uid);
      if (index != -1) {
        _allUsers[index] = _allUsers[index].copyWith(role: newRole);
      }
      if (_profile?.uid == uid) {
        _profile = _profile?.copyWith(role: newRole);
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  Future<bool> deleteUserAdmin(String uid) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _profileService.deleteUser(uid);
      _allUsers.removeWhere((u) => u.uid == uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al eliminar usuario: $e';
      
      // Local fallback
      _allUsers.removeWhere((u) => u.uid == uid);
      
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }
}
