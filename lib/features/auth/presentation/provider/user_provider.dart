// lib/features/auth/presentation/provider/user_provider.dart
import 'package:flutter/material.dart';
import '../../data/firebase_auth_service.dart';
import '../../data/user_storage_service.dart';
import '../../domain/user_model.dart';

class UserProvider with ChangeNotifier {
  final FirebaseAuthService _authService;
  UserProvider({FirebaseAuthService? authService})
    : _authService = authService ?? FirebaseAuthService();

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

  // NEW: central login that also persists remember-me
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
      await _authService.logout(); // sign out from Firebase
      await UserStorageService.clearUserCredentials(); // clear remember_me + user_id
      _currentUser = null;
    } catch (e) {
      _setError('Failed to logout');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> autoLogin() async {
    _setLoading(true);
    _setError(null);
    try {
      final storedUserId = await UserStorageService.getStoredUserId();
      if (storedUserId == null) {
        _setLoading(false);
        return false;
      }
      final user = await _authService.getUserById(storedUserId);
      if (user == null) {
        await UserStorageService.clearUserCredentials();
        _setLoading(false);
        return false;
      }
      _currentUser = user;
      _setLoading(false);
      return true;
    } catch (_) {
      await UserStorageService.clearUserCredentials();
      _setError('Failed to auto-login');
      _setLoading(false);
      return false;
    }
  }

  // favourites unchanged…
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
