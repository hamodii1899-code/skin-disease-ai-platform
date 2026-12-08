// cubits/token_cubit.dart
import 'package:bloc/bloc.dart';

class TokenCubit extends Cubit<Map<String, dynamic>> {
  TokenCubit() : super({});

  void setToken(String token) {
    emit({'token': token});
  }

  void clearTokenAndSectionId() {
    emit({});
  }
  
  String? getToken() => state['token'];

}

