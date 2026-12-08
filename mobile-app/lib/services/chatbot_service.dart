
import 'package:medicalapp/helper/api.dart';

class ChatbotService {
  Future<Map<String, dynamic>> sendMessage({
    required String message,
    required String userId,
  }) async {
    final data = await Api().post(
      url: 'http://192.168.43.220:8000/chat',
      body: {
        'message': message,
        'user_id': userId,
      },
    );

    if (data != null && data['answer'] != null) {
      return {
        'answer': data['answer'],
        'disease': data['disease'],
        'handled_by': data['handled_by'],
        'is_derma': data['is_derma'],
        'is_treatment_question': data['is_treatment_question'],
      };
    } else {
      throw Exception('Chatbot failed');
    }
  }
}
