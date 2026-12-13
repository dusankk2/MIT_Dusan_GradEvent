import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/data/mock_data.dart';
import 'package:prvaapk/models/user_model.dart';
import 'package:prvaapk/services/api_client.dart';
import 'package:prvaapk/services/api_exception.dart';
import 'package:prvaapk/services/token_storage_service.dart';

/// Rezultat autentifikacije koji vraca korisnika i JWT token.
class AuthResult {
  const AuthResult({required this.user, required this.token});

  final UserModel user;
  final String token;
}

/// Servis za prijavu, registraciju, ocitavanje sesije i azuriranje profila.
class AuthService {
  AuthService({
    required ApiClient apiClient,
    required TokenStorageService tokenStorage,
  })  : _apiClient = apiClient,
        _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorageService _tokenStorage;

  // In-memory store za KT2 mock rezim (deli se sa AdminService-om).
  static final List<UserModel> mockUsers = List<UserModel>.from(MockData.users);

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 450));
      final normalized = email.trim().toLowerCase();
      final user = mockUsers.where((u) => u.email.toLowerCase() == normalized);
      if (user.isEmpty || password.length < 6) {
        throw const ApiException(
          message: 'Pogresan e-mail ili lozinka.',
          statusCode: 401,
        );
      }
      final found = user.first;
      if (found.isBlocked) {
        throw const ApiException(
          message: 'Vas nalog je blokiran od strane administratora.',
          statusCode: 403,
        );
      }
      final mockToken = 'mock_jwt_${found.id}';
      await _tokenStorage.saveSession(token: mockToken, userId: found.id);
      return AuthResult(user: found, token: mockToken);
    }

    final data = await _apiClient.post(
      ApiEndpoints.login,
      auth: false,
      body: {'email': email.trim(), 'password': password},
    ) as Map<String, dynamic>;

    final token = (data['token'] ?? '').toString();
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await _tokenStorage.saveSession(token: token, userId: user.id);
    return AuthResult(user: user, token: token);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String city,
  }) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 500));
      final normalized = email.trim().toLowerCase();
      final exists = mockUsers.any((u) => u.email.toLowerCase() == normalized);
      if (exists) {
        throw const ApiException(
          message: 'Korisnik sa ovom e-mail adresom vec postoji.',
          statusCode: 409,
        );
      }
      final newUser = UserModel(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: normalized,
        role: UserRole.user,
        city: city.trim().isEmpty ? 'Novi Sad' : city.trim(),
        bio: 'Novi clan GradEvent zajednice.',
        createdAt: DateTime.now(),
      );
      mockUsers.add(newUser);
      final mockToken = 'mock_jwt_${newUser.id}';
      await _tokenStorage.saveSession(token: mockToken, userId: newUser.id);
      return AuthResult(user: newUser, token: mockToken);
    }

    final data = await _apiClient.post(
      ApiEndpoints.register,
      auth: false,
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'city': city.trim(),
      },
    ) as Map<String, dynamic>;

    final token = (data['token'] ?? '').toString();
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await _tokenStorage.saveSession(token: token, userId: user.id);
    return AuthResult(user: user, token: token);
  }

  Future<UserModel?> restoreSession() async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) return null;

    if (AppConstants.useMockApi) {
      final userId = await _tokenStorage.getUserId();
      final matches = mockUsers.where((u) => u.id == userId && !u.isBlocked);
      return matches.isNotEmpty ? matches.first : null;
    }

    try {
      final data = await _apiClient.get(ApiEndpoints.me) as Map<String, dynamic>;
      return UserModel.fromJson((data['user'] ?? data) as Map<String, dynamic>);
    } on ApiException {
      await _tokenStorage.clearSession();
      return null;
    }
  }

  Future<UserModel> updateProfile({
    required UserModel currentUser,
    required String name,
    required String city,
    required String bio,
  }) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 350));
      final updated = currentUser.copyWith(
        name: name.trim(),
        city: city.trim(),
        bio: bio.trim(),
      );
      final idx = mockUsers.indexWhere((u) => u.id == currentUser.id);
      if (idx != -1) mockUsers[idx] = updated;
      return updated;
    }

    final data = await _apiClient.put(
      ApiEndpoints.updateProfile,
      body: {
        'name': name.trim(),
        'city': city.trim(),
        'bio': bio.trim(),
      },
    ) as Map<String, dynamic>;
    return UserModel.fromJson((data['user'] ?? data) as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _tokenStorage.clearSession();
  }
}
