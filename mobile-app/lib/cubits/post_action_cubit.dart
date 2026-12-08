// cubits/post_action_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/services/post_service.dart';

class PostActionCubit extends Cubit<bool> {
  PostActionCubit() : super(false);

  final PostService _service = PostService();

  Future<void> deletePost({
    required String token,
    required String postId,
  }) async {
    emit(true); // loading

    try {
      await _service.deletepost(
        token: token,
        body: {
          "postId": postId,
        },
      );
    } catch (e) {
      print('Delete post error: $e');
    }

    emit(false); // done
  }
}
