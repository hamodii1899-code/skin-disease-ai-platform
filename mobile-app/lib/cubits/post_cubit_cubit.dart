// cubits/post_cubit_cubit.dart

import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/models/post_model.dart';
import 'package:medicalapp/services/post_service.dart';

class PostCubit extends Cubit<List<PostModel>> {
  final PostService _postService = PostService();

  PostCubit() : super([]);

  Future<void> fetchPosts(String token) async {
    try {
      final posts = await _postService.getallposts(token);
      print('Fetched posts: ${posts.length}');
      emit(posts);
    } catch (e) {
      print('Error fetching posts: $e');
      emit([]);
    }
  }

  Future<void> addPost({
    required String token,
    required File image,
    required String description,
  }) async {
    try {
      await _postService.createpost(
        token: token,
        image: image,
        description: description,
      );
      await fetchPosts(token);
    } catch (e) {
      print('Error adding post: $e');
    }
  }

  Future<void> updatePost({
    required String token,
    required String postId,
    required String newDescription,
  }) async {
    try {
      await _postService.updatepost(
        token: token,
        body: {
          "postId": postId,
          "description": newDescription,
        },
      );
      await fetchPosts(token);
    } catch (e) {
      print('Error updating post: $e');
    }
  }

  Future<void> deletePost({
    required String token,
    required String postId,
  }) async {
    try {
      await _postService.deletepost(
        token: token,
        body: {
          "postId": postId,
        },
      );
      await fetchPosts(token);
    } catch (e) {
      print('Error deleting post: $e');
    }
  }
}
