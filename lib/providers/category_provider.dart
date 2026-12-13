import 'package:flutter/foundation.dart';
import 'package:prvaapk/models/category_model.dart';
import 'package:prvaapk/services/api_exception.dart';
import 'package:prvaapk/services/category_service.dart';

/// Upravljanje listom kategorija i administratorskim CRUD operacijama.
class CategoryProvider extends ChangeNotifier {
  CategoryProvider({required CategoryService categoryService})
      : _categoryService = categoryService;

  final CategoryService _categoryService;

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _categoryService.fetchCategories();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Greska pri ucitavanju kategorija.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  CategoryModel? findById(String id) {
    for (final cat in _categories) {
      if (cat.id == id) return cat;
    }
    return null;
  }

  Future<bool> addCategory(CategoryModel category) async {
    try {
      final created = await _categoryService.createCategory(category);
      _categories = [..._categories, created];
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCategory(CategoryModel category) async {
    try {
      final updated = await _categoryService.updateCategory(category);
      _categories = _categories
          .map((c) => c.id == updated.id ? updated : c)
          .toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCategory(String id) async {
    try {
      await _categoryService.deleteCategory(id);
      _categories = _categories.where((c) => c.id != id).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }
}
