import 'package:flutter/material.dart';
import 'package:learnova/theme/constants/app_colors.dart';

class BeforeQuizWarning extends StatelessWidget {
  final String tip;
  final IconData? icon;
  const BeforeQuizWarning({super.key, required this.icon, required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(.03)),
        ],
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            padding: const EdgeInsets.all(10),

            decoration: BoxDecoration(
              color: AppColors.background,

              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: AppColors.purple),
          ),

          const SizedBox(width: 12),

          Expanded(child: Text(tip)),
        ],
      ),
    );
  }
}
