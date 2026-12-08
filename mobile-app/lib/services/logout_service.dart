// services/logout_service.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/token_cubit.dart';
import '../cubits/username_cubit.dart';

void logout({
  required BuildContext context,
}) {
  // 🧹 مسح التوكن
  context.read<TokenCubit>().clearTokenAndSectionId();

  // 🧹 مسح اسم المستخدم + الدور
  context.read<UsernameCubit>().clearUsername();

  // 🔁 رجوع نظيف للـ Login (بدون رجعة للخلف)
  Navigator.of(context).pushNamedAndRemoveUntil(
    '/LoginPage',
    (route) => false,
  );
}
