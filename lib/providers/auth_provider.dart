import 'package:flutter/foundation.dart';
import 'package:prvaapk/models/user_model.dart';
import 'package:prvaapk/services/api_exception.dart';
import 'package:prvaapk/services/auth_service.dart';

/// Upravljanje stanjem prijavljenog korisnika i uloge (Gost / Korisnik / Admin).
class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthService authService})
      : _authService = authService;

  final AuthService _authService;

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _currentUser != null;
  bool get isGuest => _currentUser == null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  UserRole get currentRole => _currentUser?.role ?? UserRole.guest;

  Future<void> init() async {
    if (_isInitialized) return;
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await _authService.restoreSession();
    } catch (_) {
      _currentUser = null;
    } finally {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final result = await _authService.login(
        email: email,
        password: password,
      );
      _currentUser = result.user;
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Neocekivana greska pri prijavi.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String city,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final result = await _authService.register(
        name: name,
        email: email,
        password: password,
        city: city,
      );
      _currentUser = result.user;
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Neocekivana greska pri registraciji.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String city,
    required String bio,
  }) async {
    final user = _currentUser;
    if (user == null) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await _authService.updateProfile(
        currentUser: user,
        name: name,
        city: city,
        bio: bio,
      );
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Greska pri azuriranju profila.';
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
