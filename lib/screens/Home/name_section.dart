import 'package:easy_localization/easy_localization.dart';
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

    // الحصول على AuthProvider
    final authProvider = context.watch<AuthProvider>();
    final userModel = authProvider.userModel;

    debugPrint('🖼️ Avatar URL: ${userModel?.avatarUrl}');

    // استخراج الاسم الأول
    String displayName = context.tr('guest');

    if (userModel != null && userModel.fullName.isNotEmpty) {
      displayName = userModel.fullName.split(' ').first;
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('hello_user', namedArgs: {'name': displayName}),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                context.tr('ready_to_learn'),
                style: TextStyle(fontSize: 13, color: secondaryTextColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
