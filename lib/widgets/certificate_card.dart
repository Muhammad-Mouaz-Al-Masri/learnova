import 'package:flutter/material.dart';
import 'package:learnova/theme/constants/app_colors.dart';

class CertificateCard extends StatelessWidget {
  const CertificateCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            blurRadius: 25,
            color: Colors.black.withOpacity(.05),
          )
        ],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Container(
            width: 100,
            height: 100,

            decoration: const BoxDecoration(
              shape: BoxShape.circle,

              gradient: LinearGradient(
                colors: [
                  Color(0xFF8A4DFF),
                  Color(0xFF6218D9),
                ],
              ),
            ),

            child: const Icon(
              Icons.workspace_premium,
              color: Colors.white,
              size: 50,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            "Mastery Award",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            "Validated Expert Certification",
          ),

          const SizedBox(height: 18),

          Container(
            width: 150,
            height: 4,

            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(50),
            ),

            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: .7,

              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.purple,
                  borderRadius:
                      BorderRadius.circular(50),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}