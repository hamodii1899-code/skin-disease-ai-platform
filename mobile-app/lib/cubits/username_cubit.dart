import 'package:bloc/bloc.dart';

class UsernameCubit extends Cubit<Map<String, dynamic>> {
  UsernameCubit() : super({});

  void setUsername({String? role, String? username}) {
    emit({'role': role, 'name': username});
  }

  void clearUsername() {
    emit({});
  }

  String? getUserName() => state['name'];
  String? getrole() => state['role'];
}