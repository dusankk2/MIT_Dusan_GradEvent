import 'package:flutter/foundation.dart';
import 'package:prvaapk/models/comment_model.dart';
import 'package:prvaapk/models/user_model.dart';
import 'package:prvaapk/services/admin_service.dart';
import 'package:prvaapk/services/api_exception.dart';
import 'package:prvaapk/services/comment_service.dart';

/// Upravljanje administratorskim panelom (korisnici i moderacija komentara).
class AdminProvider extends ChangeNotifier {
  AdminProvider({
    required AdminService adminService,
    required CommentService commentService,
  })  : _adminService = adminService,
        _commentService = commentService;

  final AdminService _adminService;
  final CommentService _commentService;

  List<UserModel> _users = [];
  List<CommentModel> _allComments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<UserModel> get users => List.unmodifiable(_users);
  List<CommentModel> get allComments => List.unmodifiable(_allComments);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _adminService.fetchUsers(),
        _commentService.fetchAllComments(),
      ]);
      _users = results[0] as List<UserModel>;
      _allComments = results[1] as List<CommentModel>;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Greska pri ucitavanju administratorskih podataka.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleBlockUser(String userId) async {
    try {
      final updated = await _adminService.toggleBlockUser(userId);
      _users = _users.map((u) => u.id == updated.id ? updated : u).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      await _adminService.deleteUser(userId);
      _users = _users.where((u) => u.id != userId).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteComment(String commentId) async {
    try {
      await _commentService.deleteComment(commentId);
      _allComments = _allComments.where((c) => c.id != commentId).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }
}
