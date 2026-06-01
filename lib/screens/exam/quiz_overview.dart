import 'package:flutter/material.dart';
import 'package:learnova/widgets/LEARNOVA_appbar.dart';
import 'package:learnova/widgets/before_quiz_warning.dart';
import 'package:learnova/widgets/mentor_tip_card.dart';
import 'package:provider/provider.dart';

import '../../statemangment/providers/certification_provider.dart';
import '../../theme/constants/app_colors.dart';
import '../../widgets/purple_button.dart';
import '../../widgets/info_card.dart';

import '../../widgets/certificate_card.dart';
import 'quiz_questions.dart';

class QuizOverview extends StatelessWidget {
  const QuizOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CertificationProvider>();

    return Scaffold(
      appBar: learnovaAppBar(context),
      backgroundColor: AppColors.background,

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              const Text(
                "Final Knowledge Check",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(
                "Test your mastery before certification",
                style: TextStyle(color: AppColors.greyText),
              ),

              const SizedBox(height: 25),

              // 🎯 إعادة استخدام ويدجت جاهز
              Center(child: const CertificateCard()),

              const SizedBox(height: 25),

              // Info Cards
              Row(
                children: [
                  Expanded(
                    child: InfoCard(
                      icon: Icons.question_mark_outlined,
                      title: provider.questions.length.toString(),
                      subtitle: 'Questions',
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: InfoCard(
                      icon: Icons.timer,
                      title: provider.formattedTime,
                      subtitle: 'Minutes',
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: InfoCard(
                      icon: Icons.star,
                      title: '${provider.passRate}%',
                      subtitle: 'To pass',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8,),
BeforeQuizWarning(icon: Icons.hourglass_bottom, tip: 'You can only take yhis quiz once every 24hr'),
              SizedBox(height: 8,),
BeforeQuizWarning(icon: Icons.wifi, tip: 'Ensure you have stable connection before starting'),
              SizedBox(height: 8,),
              BeforeQuizWarning(
               icon: Icons.remove_red_eye, tip: 'Browser tab switching is monitored to protect from cheating'),


              SizedBox(height: 16),
              //const Spacer(),
              PurpleButton(
                title: "Start Exam",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const QuizQuestionScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

}
