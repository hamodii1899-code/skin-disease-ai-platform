
import 'package:medicalapp/helper/api.dart';
import 'package:medicalapp/models/post_model.dart';

class SearchService {
  Future<List<PostModel>> searchDiseases(
      {required token, required String value}) async {
    dynamic data = await Api().post(
        url: 'https://ac20cf.com/api/search',
        body: {'name': value},
        token: token);

    List<PostModel> searchlist = [];

    if (data != null && data is List) {
      for (var item in data) {
        searchlist.add(PostModel.fromJson(item));
      }
    }

    return searchlist;
  }
}
