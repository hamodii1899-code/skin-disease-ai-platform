import 'package:medicalapp/helper/api.dart';

import '../models/user_model.dart';

class UserInfoService {
  Future<UserModel> getuserinfo(String token) async {
    dynamic data = await Api().get(
      url: 'http://192.168.43.220:5000/api/profile',
      token: token,
    );

    UserModel userModel = UserModel.fromJson(data['data']);

    return userModel;
  }

  Future<void> updateuserinfo(
      {required String token, required Map<String, dynamic> body}) async {
    dynamic data = await Api()
        .post(url: 'http://192.168.43.220:5000/api/profile', body: body, token: token);

    return data;
  }
}
