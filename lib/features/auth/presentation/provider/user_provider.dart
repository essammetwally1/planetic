import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';

import '../../data/firebase_auth_service.dart';
import '../../data/user_storage_service.dart';
import '../../domain/user_model.dart';

// NEW: profile repo bridges Firebase <-> Supabase for profile ops
import 'package:planetic/features/profile/data/profile_repository.dart';

class UserProvider with ChangeNotifier {
  final FirebaseAuthService _authService;
  final ProfileRepository _profileRepo;

  UserProvider({
    FirebaseAuthService? authService,
    ProfileRepository? profileRepository,
  }) : _authService = authService ?? FirebaseAuthService(),
       _profileRepo = profileRepository ?? const ProfileRepository();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(String? e) {
    _error = e;
    notifyListeners();
  }

  void updateCurrentUser(UserModel? user) {
    _currentUser = user;
    _error = null;
    notifyListeners();
  }

  // ===== Auth =====

  /// Central login that also persists remember-me state.
  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _authService.login(email: email, password: password);
      _currentUser = user;

      await UserStorageService.saveUserCredentials(
        userId: user.id,
        rememberMe: rememberMe,
      );

      _setLoading(false);
      return true;
    } catch (_) {
      _setError('Login failed');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.logout(); // Firebase sign out
      await UserStorageService.clearUserCredentials(); // clear remember_me + user_id
      _currentUser = null;
    } catch (e) {
      _setError('Failed to logout');
    } finally {
      _setLoading(false);
    }
  }

  /// Tries to restore session from local storage, then fetches user by id.
  // inside UserProvider
  Future<bool> autoLogin() async {
    _setLoading(true);
    _setError(null);
    try {
      final storedUserId = await UserStorageService.getStoredUserId();

      // No remembered user → make sure state is clean and bail
      if (storedUserId == null) {
        _currentUser = null;
        _setLoading(false);
        return false;
      }

      final user = await _authService.getUserById(storedUserId);
      if (user == null) {
        await UserStorageService.clearUserCredentials();
        _currentUser = null;
        _setLoading(false);
        return false;
      }

      _currentUser = user;
      _setLoading(false);
      return true;
    } catch (_) {
      await UserStorageService.clearUserCredentials();
      _currentUser = null;
      _setError('Failed to auto-login');
      _setLoading(false);
      return false;
    }
  }

  // ===== Profile actions (NEW) =====

  /// Update display name in Firestore and reflect it locally.
  Future<void> updateDisplayName(String name) async {
    if (_currentUser == null) return;
    _setLoading(true);
    _setError(null);
    try {
      await _profileRepo.updateName(_currentUser!.id, name);
      _currentUser = _currentUser!.copyWith(name: name);
    } catch (e) {
      _setError('Failed to update name');
    } finally {
      _setLoading(false);
    }
  }

  /// Upload avatar to Supabase, save URL to Firestore, then update local model.
  Future<void> updateUserProfileImage(String imagePath) async {
    if (_currentUser == null) return;
    _setLoading(true);
    _setError(null);
    try {
      final url = await _profileRepo.uploadAvatar(
        _currentUser!.id,
        File(imagePath),
      );
      if (url != null && url.isNotEmpty) {
        log(url);
        log(url.toString());
        _currentUser = _currentUser!.copyWith(imageUrl: url);
        notifyListeners(); // make sure UI repaints
      } else {
        throw StateError('Empty URL returned from storage');
      }
    } catch (e) {
      _setError('Failed to update profile image');
      rethrow; // let UI layer decide whether to toast error
    } finally {
      _setLoading(false);
    }
  }

  /// Delete avatar from Supabase and clear Firestore imageUrl.
  Future<void> deleteUserAvatar() async {
    if (_currentUser == null) return;
    _setLoading(true);
    _setError(null);
    try {
      await _profileRepo.deleteAvatar(_currentUser!.id);
      _currentUser = _currentUser!.copyWith(imageUrl: '');
    } catch (e) {
      _setError('Failed to delete avatar');
    } finally {
      _setLoading(false);
    }
  }

  /// Change password via Firebase Auth (re-auth inside repo).
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      await _profileRepo.resetPassword(oldPassword, newPassword);
    } catch (e) {
      _setError('Failed to reset password');
    } finally {
      _setLoading(false);
    }
  }

  // ===== Favourites (unchanged in Firestore – optimistic local updates) =====

  bool isFavourite(String eventId) =>
      _currentUser?.favouriteEventsIds.contains(eventId) ?? false;

  void addToFavourites(String eventId) {
    if (_currentUser == null) return;
    final favs = _currentUser!.favouriteEventsIds;
    if (!favs.contains(eventId)) {
      favs.add(eventId);
      notifyListeners();
    }
  }

  void removeFromFavourites(String eventId) {
    if (_currentUser == null) return;
    _currentUser!.favouriteEventsIds.remove(eventId);
    notifyListeners();
  }
}
