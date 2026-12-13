import 'package:flutter/foundation.dart';
import 'package:prvaapk/models/comment_model.dart';
import 'package:prvaapk/services/api_exception.dart';
import 'package:prvaapk/services/comment_service.dart';

/// Upravljanje komentarima za pojedinacne dogadjaje.
class CommentProvider extends ChangeNotifier {
  CommentProvider({required CommentService commentService})
      : _commentService = commentService;

  final CommentService _commentService;

  final Map<String, List<CommentModel>> _commentsByEvent = {};
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<CommentModel> commentsForEvent(String eventId) {
    return List.unmodifiable(_commentsByEvent[eventId] ?? const []);
  }

  Future<void> loadComments(String eventId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await _commentService.fetchCommentsForEvent(eventId);
      _commentsByEvent[eventId] = list;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Greska pri ucitavanju komentara.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addComment({
    required String eventId,
    required String authorId,
    required String authorName,
    required String authorRole,
    required String content,
  }) async {
    _errorMessage = null;
    try {
      final created = await _commentService.addComment(
        eventId: eventId,
        authorId: authorId,
        authorName: authorName,
        authorRole: authorRole,
        content: content,
      );
      final current = _commentsByEvent[eventId] ?? [];
      _commentsByEvent[eventId] = [created, ...current];
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteComment({
    required String commentId,
    required String eventId,
  }) async {
    try {
      await _commentService.deleteComment(commentId);
      final current = _commentsByEvent[eventId] ?? [];
      _commentsByEvent[eventId] =
          current.where((c) => c.id != commentId).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }
}
