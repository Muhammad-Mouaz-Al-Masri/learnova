import 'package:flutter/material.dart';
import '../theme/constants/app_colors.dart';

PreferredSizeWidget learnovaAppBar(BuildContext context) {
  return AppBar(
    elevation: 0,
    backgroundColor: AppColors.background,

    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new),
      color: AppColors.purple,
      onPressed: () {
        Navigator.pop(context);
      },
    ),

    title: const Text(
      "LEARNOVA",
      style: TextStyle(
        color: AppColors.purple,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    ),

    centerTitle: true,
  );
}