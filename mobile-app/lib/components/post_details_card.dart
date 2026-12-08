
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/ai_feedback_cubit.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/cubits/username_cubit.dart';
import 'package:medicalapp/models/post_model.dart';

class PostDetailsCard extends StatefulWidget {
  final PostModel post;

  const PostDetailsCard({
    super.key,
    required this.post,
  });

  @override
  State<PostDetailsCard> createState() => _PostDetailsCardState();
}

class _PostDetailsCardState extends State<PostDetailsCard> {
  bool showImage = false;
  bool feedbackSent = false; // ⬅️ يخفي الأزرار فقط

  final List<String> diseases = [
    'acne_rosacea',
    'actinic_keratosis_basal_carcinoma',
    'atopic_dermatitis',
    'bacterial_infections',
    'bullous_disease',
    'contact_dermatitis',
    'dermatofibroma',
    'drug_eruptions',
    'eczema',
    'fungal_infections',
    'hair_disorders',
    'herpes_hp_stds',
    'infestations_bites',
    'lupus_connective_tissue',
    'melanocytic_nevi',
    'melanoma',
    'nail_diseases',
    'pigmentation_disorders',
    'psoriasis_lichen_planus',
    'seborrheic_keratosis',
    'systemic_disease',
    'urticaria_hives',
    'vascular_lesions',
    'vasculitis',
    'warts_molluscum_viral',
  ];

  void _showAiDescriptionDialog(BuildContext context, String description) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: itemscolor,
        title: const Text(
          'AI Description',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            description,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<String?> _showDiseasePicker(BuildContext context) async {
    return showModalBottomSheet<String>(
      context: context,
      builder: (_) => ListView(
        children: diseases
            .map(
              (d) => ListTile(
                title: Text(d),
                onTap: () => Navigator.pop(context, d),
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final role = context.read<UsernameCubit>().getrole();
    final token = context.read<TokenCubit>().getToken();

    return Container(
      margin: EdgeInsets.all(12.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: itemscolor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ================= USER =================
          Row(
            children: [
              const CircleAvatar(radius: 18, child: Icon(Icons.person)),
              SizedBox(width: 10.w),
              Text(
                post.username ?? 'no name',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          /// ================= DESCRIPTION =================
          Text(
            post.description ?? '',
            style: TextStyle(color: Colors.white, fontSize: 15.sp),
          ),

          SizedBox(height: 12.h),

          /// ================= IMAGE =================
          if (post.fixedImage.isNotEmpty)
            Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: post.isBloody
                      ? ImageFiltered(
                          imageFilter: ImageFilter.blur(
                            sigmaX: showImage ? 0 : 12,
                            sigmaY: showImage ? 0 : 12,
                          ),
                          child: Image.network(
                            post.fixedImage,
                            height: 240.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.network(
                          post.fixedImage,
                          height: 240.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                ),
                if (post.isBloody && !showImage)
                  ElevatedButton(
                    onPressed: () {
                      setState(() => showImage = true);
                    },
                    child: const Text('Show more'),
                  ),
              ],
            ),

          /// ================= AI SECTION (دائمًا ظاهر) =================
          if (post.disease != null && post.disease!.isNotEmpty) ...[
            SizedBox(height: 16.h),

            GestureDetector(
              onTap: () {
                if (post.aiDesc != null && post.aiDesc!.isNotEmpty) {
                  _showAiDescriptionDialog(context, post.aiDesc!);
                }
              },
              child: Row(
                children: [
                  Image.asset(
                    'lib/assets/output-onlinegiftools (11).gif',
                    width: 50.w,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        post.disease!,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// ================= YES / NO (دكتور فقط) =================
            if (role == 'doctor' && token != null && !feedbackSent) ...[
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: () {
                        context.read<AiFeedbackCubit>().submitFeedback(
                              token: token,
                              postId: post.id!,
                              isCorrect: true,
                              correctDisease: post.disease!,
                            );
                        setState(() => feedbackSent = true);
                      },
                      child: const Text('Yes'),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () async {
                        final selected =
                            await _showDiseasePicker(context);
                        if (selected == null) return;

                        context.read<AiFeedbackCubit>().submitFeedback(
                              token: token,
                              postId: post.id!,
                              isCorrect: false,
                              correctDisease: selected,
                            );
                        setState(() => feedbackSent = true);
                      },
                      child: const Text('No'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
