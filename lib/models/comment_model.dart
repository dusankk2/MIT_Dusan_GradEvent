/// Model komentara na dogadjaju (kompatibilan sa MongoDB Comment kolekcijom).
class CommentModel {
  const CommentModel({
    required this.id,
    required this.eventId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.authorRole = 'user',
    this.isFlagged = false,
  });

  final String id;
  final String eventId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;
  final String authorRole;
  final bool isFlagged;

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final rawAuthor = json['author'] ?? json['authorId'];
    String parsedAuthorId = '';
    String parsedAuthorName = (json['authorName'] ?? 'Korisnik').toString();
    String parsedRole = (json['authorRole'] ?? 'user').toString();

    if (rawAuthor is Map<String, dynamic>) {
      parsedAuthorId = (rawAuthor['_id'] ?? rawAuthor['id'] ?? '').toString();
      parsedAuthorName = (rawAuthor['name'] ?? parsedAuthorName).toString();
      parsedRole = (rawAuthor['role'] ?? parsedRole).toString();
    } else if (rawAuthor != null) {
      parsedAuthorId = rawAuthor.toString();
    }

    return CommentModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      eventId: (json['event'] ?? json['eventId'] ?? '').toString(),
      authorId: parsedAuthorId,
      authorName: parsedAuthorName,
      content: (json['content'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      authorRole: parsedRole,
      isFlagged: json['isFlagged'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'authorRole': authorRole,
      'isFlagged': isFlagged,
    };
  }

  CommentModel copyWith({
    String? id,
    String? eventId,
    String? authorId,
    String? authorName,
    String? content,
    DateTime? createdAt,
    String? authorRole,
    bool? isFlagged,
  }) {
    return CommentModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      authorRole: authorRole ?? this.authorRole,
      isFlagged: isFlagged ?? this.isFlagged,
    );
  }
}
