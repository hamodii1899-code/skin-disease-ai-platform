
class CommentModel {
  final String id;
  final String postId;
  final String text;
  final String username;
  final String role;

  CommentModel({
    required this.id,
    required this.postId,
    required this.text,
    required this.username,
    required this.role,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];

    return CommentModel(
      id: json['_id']?.toString() ?? '',
      postId: json['post']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      username: user?['name']?.toString() ?? 'Unknown',
      role: user?['role']?.toString() ?? 'patient',
    );
  }

  bool get isDoctor => role == 'doctor';
}
