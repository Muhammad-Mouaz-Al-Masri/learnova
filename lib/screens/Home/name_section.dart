import 'package:flutter/material.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:provider/provider.dart';

class NameSection extends StatelessWidget {
  const NameSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final primaryColor = theme.primaryColor;

    // ✅ الحصول على AuthProvider
    final authProvider = context.watch<AuthProvider>();
    final userModel = authProvider.userModel;

    // ✅ استخراج الاسم
    String displayName = 'Guest';
    if (userModel != null && userModel.fullName.isNotEmpty) {
      displayName = userModel.fullName.split(' ').first; // الاسم الأول
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $displayName 👋',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ready to learn something new today?',
                style: TextStyle(fontSize: 13, color: secondaryTextColor),
              ),
            ],
          ),
        ),
        // ✅ صورة المستخدم
        CircleAvatar(
          radius: 24,
          backgroundColor: primaryColor.withOpacity(0.1),
          backgroundImage:
              userModel?.avatarUrl != null && userModel!.avatarUrl!.isNotEmpty
              ? NetworkImage(userModel.avatarUrl!)
              : null,
          child: userModel?.avatarUrl == null || userModel!.avatarUrl!.isEmpty
              ? Icon(Icons.person, color: primaryColor)
              : null,
        ),
      ],
    );
  }
}
