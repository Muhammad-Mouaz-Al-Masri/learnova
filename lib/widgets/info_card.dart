import 'package:flutter/material.dart';
import 'package:learnova/theme/constants/app_colors.dart';

class InfoCard extends StatelessWidget {
  IconData icon=Icons.abc;
  String title='';
  String subtitle='';
   InfoCard({
    super.key,
    required  this.icon,
    required  this.title,
    required  this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🟣 Icon (perfect center)
          Container(
            width: 45,
            height: 45,
            alignment: Alignment.center, // 🔥 أهم سطر
            decoration: BoxDecoration(
              color: AppColors.purple.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.purple),
          ),

          const SizedBox(height: 4),

          // 🔥 Title
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          // 🌫 Subtitle
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.greyText.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
