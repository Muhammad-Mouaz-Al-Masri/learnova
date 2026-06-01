import 'package:flutter/material.dart';
import '../../theme/constants/app_colors.dart';

class QuizOptionTile extends StatelessWidget {
  final String text;
  final String letter;
  final bool selected;
  final VoidCallback onTap;

  const QuizOptionTile({
    super.key,
    required this.text,
    required this.letter,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),

        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: selected
              ? AppColors.purple
              : Colors.white,

          borderRadius: BorderRadius.circular(18),

          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],

          border: Border.all(
            color: selected
                ? AppColors.purple
                : Colors.transparent,
          ),
        ),

        child: Row(
          children: [

            // Letter Circle
            Container(
              width: 35,
              height: 35,

              alignment: Alignment.center,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: selected
                    ? Colors.white
                    : AppColors.progressBackground,
              ),

              child: Text(
                letter,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: selected
                      ? AppColors.purple
                      : Colors.black,
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Text
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,

                  color: selected
                      ? Colors.white
                      : Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}