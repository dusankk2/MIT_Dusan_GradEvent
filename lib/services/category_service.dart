import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/data/mock_data.dart';
import 'package:prvaapk/models/category_model.dart';
import 'package:prvaapk/services/api_client.dart';

/// Servis za preuzimanje i administratorsko upravljanje kategorijama.
class CategoryService {
  CategoryService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  static final List<CategoryModel> mockCategories =
      List<CategoryModel>.from(MockData.categories);

  Future<List<CategoryModel>> fetchCategories() async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 200));
      return List<CategoryModel>.from(mockCategories);
    }

    final data = await _apiClient.get(ApiEndpoints.categories, auth: false);
    final list = data is List ? data : (data['categories'] as List? ?? []);
    return list
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CategoryModel> createCategory(CategoryModel category) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 250));
      final created = category.copyWith(
        id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
      );
      mockCategories.add(created);
      return created;
    }

    final data = await _apiClient.post(
      ApiEndpoints.categories,
      body: category.toJson(),
    ) as Map<String, dynamic>;
    return CategoryModel.fromJson(
      (data['category'] ?? data) as Map<String, dynamic>,
    );
  }

  Future<CategoryModel> updateCategory(CategoryModel category) async {
    if (AppConstants.useMockApi) {
      final index = mockCategories.indexWhere((c) => c.id == category.id);
      if (index != -1) mockCategories[index] = category;
      return category;
    }

    final data = await _apiClient.put(
      ApiEndpoints.categoryById(category.id),
      body: category.toJson(),
    ) as Map<String, dynamic>;
    return CategoryModel.fromJson(
      (data['category'] ?? data) as Map<String, dynamic>,
    );
  }

  Future<void> deleteCategory(String id) async {
    if (AppConstants.useMockApi) {
      mockCategories.removeWhere((c) => c.id == id);
      return;
    }
    await _apiClient.delete(ApiEndpoints.categoryById(id));
  }
}
