// cubits/comment_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/models/comment_model.dart';
import 'package:medicalapp/services/comment_service.dart';

class CommentCubit extends Cubit<List<CommentModel>> {
  final CommentService service;

  CommentCubit(this.service) : super([]);

  Future<void> fetchComments(String token, String postId) async {
    final comments = await service.getAllComments(token, postId);
    emit(comments);
  }

  Future<void> addComment({
    required String token,
    required String postId,
    required String text,
  }) async {
    await service.createComment(
      token: token,
      postId: postId,
      text: text,
    );
    await fetchComments(token, postId);
  }

  Future<void> removeComment({
    required String token,
    required String postId,
    required String commentId,
  }) async {
    await service.deleteComment(
      token: token,
      commentId: commentId,
    );
    await fetchComments(token, postId);
  }
}
