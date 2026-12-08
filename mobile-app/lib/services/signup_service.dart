
import 'package:medicalapp/cubits/username_cubit.dart';
import 'package:medicalapp/helper/api.dart';

import '../cubits/token_cubit.dart';

Future<Map<String, dynamic>> signUp({ required Map<String, dynamic> body,}) async {
  try {
    final data = await Api().post(
      url: 'http://192.168.43.220:5000/api/auth/register',
      body: body,
      token: null,
    );

 if (data != null &&
        data['success'] == true &&
        data['data'] != null &&
        data['data']['token'] != null) {
      String token = data['data']['token'];
      String role = data['data']['role'];
      String name = data['data']['name'];
      TokenCubit().setToken(token);
      UsernameCubit().setUsername(role: role, username: name);

      return {'status': true, 'token': token, 'role': role, 'name': name};
    } 
    else if (data != null && data.containsKey('error')) {
      String errorMessage = data['error'];

      return {
        'status': false,
        'error': errorMessage, 
      };
    } 
    else {
      return {
        'status': false,
        'error': 'Username or Password is incorrect please try again...',
      };
    }
  } catch (e) {
    return {
      'status': false,
      'error': e.toString(),
    };
  }
}
