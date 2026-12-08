
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:medicalapp/components/commnet_list_view.dart';
import 'package:medicalapp/components/post_details_card.dart';
import 'package:medicalapp/const.dart';

import 'package:medicalapp/cubits/comment_cubit.dart';
import 'package:medicalapp/cubits/token_cubit.dart';

import 'package:medicalapp/cubits/post_cubit_cubit.dart';
import 'package:medicalapp/cubits/ai_feedback_cubit.dart';

import 'package:medicalapp/models/post_model.dart';
import 'package:medicalapp/models/comment_model.dart';
import 'package:medicalapp/services/comment_service.dart';
import 'package:medicalapp/services/post_service.dart';

class PostPage extends StatelessWidget {
  const PostPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args == null || args is! PostModel) {
      return const Scaffold(
        body: Center(child: Text('Invalid post')),
      );
    }

    final token = context.read<TokenCubit>().getToken();
    if (token == null) {
      return const Scaffold(
        body: Center(child: Text('Unauthorized')),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => CommentCubit(CommentService())
            ..fetchComments(token, args.id!),
        ),
        BlocProvider(
          create: (_) => AiFeedbackCubit(),
        ),
      ],
      child: _PostView(
        post: args,
        token: token,
      ),
    );
  }
}

class _PostView extends StatefulWidget {
  final PostModel post;
  final String token;

  const _PostView({
    required this.post,
    required this.token,
  });

  @override
  State<_PostView> createState() => _PostViewState();
}

class _PostViewState extends State<_PostView> {
  late PostModel _post;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _post = widget.post;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // ================= EDIT =================
  void _editPost() {
    final controller = TextEditingController(text: _post.description);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: itemscolor,
        title: const Text('Edit Post', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              final newDesc = controller.text.trim();
              if (newDesc.isEmpty) return;

              await context.read<PostCubit>().updatePost(
                    token: widget.token,
                    postId: _post.id!,
                    newDescription: newDesc,
                  );

              setState(() {
                _post = PostModel(
                  id: _post.id,
                  username: _post.username,
                  description: newDesc,
                  image: _post.image,
                  disease: _post.disease,
                  aiDesc: _post.aiDesc,
                  isBloody: _post.isBloody,
                );
              });

              Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  void _deletePost() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: itemscolor,
        title: const Text('Delete Post', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to delete this post?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              await context.read<PostCubit>().deletePost(
                    token: widget.token,
                    postId: _post.id!,
                  );

              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ================= REPORT =================
  void _reportPost() {
    String reason = 'Inappropriate content';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: itemscolor,
        title: const Text('Report Post', style: TextStyle(color: Colors.white)),
        content: DropdownButtonFormField<String>(
          value: reason,
          dropdownColor: itemscolor,
          style: const TextStyle(color: Colors.white),
          items: const [
            DropdownMenuItem(
              value: 'Inappropriate content',
              child: Text('Inappropriate content'),
            ),
            DropdownMenuItem(
              value: 'Violence / Blood',
              child: Text('Violence / Blood'),
            ),
            DropdownMenuItem(
              value: 'Spam',
              child: Text('Spam'),
            ),
            DropdownMenuItem(
              value: 'Other',
              child: Text('Other'),
            ),
          ],
          onChanged: (val) => reason = val!,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              await PostService().reportpost(
                token: widget.token,
                body: {
                  "postId": _post.id,
                  "reason": reason,
                },
              );

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Post reported successfully'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Report', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: homecolor,
      appBar: AppBar(
        backgroundColor: itemscolor,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: const Text('Comments', style: TextStyle(color: Colors.white)),
      ),
      body: BlocBuilder<CommentCubit, List<CommentModel>>(
        builder: (context, comments) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// ===== USER + ACTIONS =====
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: itemscolor,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Colors.white,
                                    child: Icon(Icons.person,
                                        size: 16, color: Colors.black),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _post.username ?? 'no name',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            _ActionCircle(icon: Icons.edit, onTap: _editPost),
                            const SizedBox(width: 8),
                            _ActionCircle(
                                icon: Icons.delete, onTap: _deletePost),
                            const SizedBox(width: 8),
                            _ActionCircle(
                              icon: Icons.flag,
                              onTap: _reportPost,
                              iconColor: Colors.orange,
                            ),
                          ],
                        ),
                      ),

                      /// ===== POST DETAILS (AI FEEDBACK SAFE) =====
                      Builder(
                        builder: (context) {
                          return PostDetailsCard(post: _post);
                        },
                      ),

                      /// ===== COMMENTS TITLE =====
                      const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Text(
                          'Comments',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),

                      /// ===== COMMENTS LIST =====
                      comments.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'No comments yet',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : CommentListView(
                              postId: _post.id!,
                              comments: comments,
                            ),
                    ],
                  ),
                ),
              ),

              /// ================= ADD COMMENT (نفس القديم) =================
              Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 12,
                  top: 10,
                  bottom:
                      MediaQuery.of(context).viewInsets.bottom + 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        minLines: 1,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Write a comment...',
                          filled: true,
                          fillColor:
                              const Color.fromARGB(255, 240, 240, 240),
                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (_commentController.text.trim().isEmpty) return;

                        context.read<CommentCubit>().addComment(
                              token: widget.token,
                              postId: _post.id!,
                              text:
                                  _commentController.text.trim(),
                            );

                        _commentController.clear();
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: itemscolor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: itemscolor.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// ================= ACTION BUTTON =================
class _ActionCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _ActionCircle({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: itemscolor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
    );
  }
}
