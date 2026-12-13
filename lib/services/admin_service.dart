import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/models/user_model.dart';
import 'package:prvaapk/services/api_client.dart';
import 'package:prvaapk/services/auth_service.dart';

/// Administratorski servis za upravljanje korisnickim nalozima.
class AdminService {
  AdminService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<UserModel>> fetchUsers() async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 250));
      return List<UserModel>.from(AuthService.mockUsers);
    }

    final data = await _apiClient.get(ApiEndpoints.adminUsers);
    final list = data is List ? data : (data['users'] as List? ?? []);
    return list
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<UserModel> toggleBlockUser(String userId) async {
    if (AppConstants.useMockApi) {
      final index = AuthService.mockUsers.indexWhere((u) => u.id == userId);
      final current = AuthService.mockUsers[index];
      final updated = current.copyWith(isBlocked: !current.isBlocked);
      AuthService.mockUsers[index] = updated;
      return updated;
    }

    final data = await _apiClient.patch(
      ApiEndpoints.adminToggleBlockUser(userId),
    ) as Map<String, dynamic>;
    return UserModel.fromJson((data['user'] ?? data) as Map<String, dynamic>);
  }

  Future<void> deleteUser(String userId) async {
    if (AppConstants.useMockApi) {
      AuthService.mockUsers.removeWhere((u) => u.id == userId);
      return;
    }
    await _apiClient.delete(ApiEndpoints.adminDeleteUser(userId));
  }
}
