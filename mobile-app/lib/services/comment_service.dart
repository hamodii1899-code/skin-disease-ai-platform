// services/comment_service.dart

import 'package:medicalapp/helper/api.dart';
import 'package:medicalapp/models/comment_model.dart';

class CommentService {
  Future<List<CommentModel>> getAllComments(
    String token,
    String postId,
  ) async {
    final data = await Api().post(
      url: 'http://192.168.43.220:5000/api/comments/all',
      body: {'postId': postId},
      token: token,
    );

    if (data != null && data['success'] == true) {
      return (data['data']['comments'] as List)
          .map((e) => CommentModel.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<void> createComment({
    required String token,
    required String postId,
    required String text,
  }) async {
    await Api().post(
      url: 'http://192.168.43.220:5000/api/comments/create',
      body: {
        'postId': postId,
        'text': text,
      },
      token: token,
    );
  }

  Future<void> deleteComment({
    required String token,
    required String commentId,
  }) async {
    await Api().post(
      url: 'http://192.168.43.220:5000/api/comments/delete',
      body: {'commentId': commentId},
      token: token,
    );
  }
}
