
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:medicalapp/helper/api.dart';
import 'package:medicalapp/models/post_model.dart';

class PostService {

  /// ================= GET ALL POSTS =================
  Future<List<PostModel>> getallposts(String token) async {
    dynamic data = await Api().post(
      url: 'http://192.168.43.220:5000/api/posts/all',
      token: token,
      body: {
      },
    );

    List<PostModel> postslist = [];

    if (data != null && data['success'] == true) {
      List<dynamic> posts = data['data']['posts'];
      for (var post in posts) {
        postslist.add(PostModel.fromJson(post));
      }
    }

    return postslist;
  }

  /// ================= CREATE POST =================
  Future<void> createpost({
    required String token,
    required File image,
    required String description,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('http://192.168.43.220:5000/api/posts'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      await http.MultipartFile.fromPath('image', image.path),
    );
    request.fields['description'] = description;

    final response = await request.send();

    if (response.statusCode != 200) {
      throw Exception('Failed to create post');
    }
  }

  /// ================= UPDATE POST =================
  Future<void> updatepost({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    await Api().post(
      url: 'http://192.168.43.220:5000/api/posts/update',
      body: body,
      token: token,
    );
  }

  /// ================= DELETE POST =================
  Future<void> deletepost({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    await Api().post(
      url: 'http://192.168.43.220:5000/api/posts/delete',
      body: body,
      token: token,
    );
  }

  /// ================= REPORT POST =================
  Future<dynamic> reportpost({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return await Api().post(
      url: 'http://192.168.43.220:5000/api/reports',
      body: body,
      token: token,
    );
  }


  Future<dynamic> sendPostFeedback({
    required String token,
    required String postId,
    required bool isCorrect,
    required String correctDisease,
  }) async {
    return await Api().post(
      url: 'http://192.168.43.220:5000/api/posts/$postId/feedback',
      token: token,
      body: {
        "isCorrect": isCorrect,
        "correctDisease": correctDisease,
      },
    );}
  /// ================= HISTORY POSTS =================
  Future<List<PostModel>> getHistoryPosts(String token) async {
    dynamic data = await Api().get(
      url: 'http://192.168.43.220:5000/api/posts/my-posts',
      token: token,
    );

    List<PostModel> postslist = [];

    if (data != null && data['success'] == true) {
      List<dynamic> posts = data['data']['posts'];
      for (var post in posts) {
        postslist.add(PostModel.fromJson(post));
      }
    }

    return postslist;
  }
}
