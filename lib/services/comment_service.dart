import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/data/mock_data.dart';
import 'package:prvaapk/models/comment_model.dart';
import 'package:prvaapk/services/api_client.dart';

/// Servis za citanje, dodavanje i moderaciju komentara na dogadjajima.
class CommentService {
  CommentService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  static final List<CommentModel> mockComments = MockData.getInitialComments();

  Future<List<CommentModel>> fetchCommentsForEvent(String eventId) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 200));
      return mockComments
          .where((c) => c.eventId == eventId)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final data = await _apiClient.get(
      ApiEndpoints.eventComments(eventId),
      auth: false,
    );
    final list = data is List ? data : (data['comments'] as List? ?? []);
    return list
        .map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CommentModel>> fetchAllComments() async {
    if (AppConstants.useMockApi) {
      return List<CommentModel>.from(mockComments)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final data = await _apiClient.get(ApiEndpoints.adminComments);
    final list = data is List ? data : (data['comments'] as List? ?? []);
    return list
        .map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CommentModel> addComment({
    required String eventId,
    required String authorId,
    required String authorName,
    required String authorRole,
    required String content,
  }) async {
    if (AppConstants.useMockApi) {
      await Future.delayed(const Duration(milliseconds: 250));
      final created = CommentModel(
        id: 'c_${DateTime.now().millisecondsSinceEpoch}',
        eventId: eventId,
        authorId: authorId,
        authorName: authorName,
        authorRole: authorRole,
        content: content.trim(),
        createdAt: DateTime.now(),
      );
      mockComments.insert(0, created);
      return created;
    }

    final data = await _apiClient.post(
      ApiEndpoints.eventComments(eventId),
      body: {'content': content.trim()},
    ) as Map<String, dynamic>;
    return CommentModel.fromJson(
      (data['comment'] ?? data) as Map<String, dynamic>,
    );
  }

  Future<void> deleteComment(String commentId) async {
    if (AppConstants.useMockApi) {
      mockComments.removeWhere((c) => c.id == commentId);
      return;
    }
    await _apiClient.delete(ApiEndpoints.commentById(commentId));
  }
}
