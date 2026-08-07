import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';

class NameSection extends StatelessWidget {
  const NameSection({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firstName = auth.userModel.firstName;
    final displayName = firstName.isNotEmpty
        ? firstName
        : 'Our guest';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, $displayName! Ready to\nlearn?',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your daily dose of intelligence awaits.',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
