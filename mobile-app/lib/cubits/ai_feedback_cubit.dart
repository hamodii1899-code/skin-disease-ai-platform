
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/services/post_service.dart';

class AiFeedbackCubit extends Cubit<bool> {
  AiFeedbackCubit() : super(false);

  final PostService _service = PostService();

  Future<void> submitFeedback({
    required String token,
    required String postId,
    required bool isCorrect,
    required String correctDisease,
  }) async {
    emit(true); // loading

    try {
      await _service.sendPostFeedback(
        token: token,
        postId: postId,
        isCorrect: isCorrect,
        correctDisease: correctDisease,
      );
    } catch (e) {
      print('AI Feedback Error: $e');
    }

    emit(false); // done
  }
}
