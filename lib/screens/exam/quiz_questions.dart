import 'package:flutter/material.dart';
import 'package:learnova/widgets/LEARNOVA_appbar.dart';
import 'package:provider/provider.dart';

import '../../statemangment/providers/certification_provider.dart';
import '../../theme/constants/app_colors.dart';
import '../../widgets/quiz_option_tile.dart';
import '../../widgets/mentor_tip_card.dart';
import '../../widgets/purple_button.dart';

class QuizQuestionScreen extends StatefulWidget {
  const QuizQuestionScreen({super.key});

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CertificationProvider>().startTimer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CertificationProvider>();
    final question = provider.currentQuestion;
    return  PopScope(
  onPopInvokedWithResult: (didPop, result) {
    if (didPop) {
      final provider = context.read<CertificationProvider>();

      provider.stopTimer();
      provider.resetQuestions();
    }
  },
      child: Scaffold(
        appBar: learnovaAppBar(context),
        backgroundColor: AppColors.background,

        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quiz progress'),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${provider.questionNumber} / ${provider.totalQuestions}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.purple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        provider.formattedTime,
                        style: const TextStyle(
                          color: AppColors.purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                LinearProgressIndicator(
                  value: provider.progress,
                  minHeight: 8,
                  backgroundColor: AppColors.progressBackground,
                  color: AppColors.purple,
                ),

                const SizedBox(height: 20),

                // ❓ Question + Options scrollable
                Expanded(
                  child: ListView(
                    children: [
                      Text(
                        question["question"],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      ...List.generate(question["answers"].length, (index) {
                        return QuizOptionTile(
                          text: question["answers"][index],
                          letter: String.fromCharCode(65 + index),
                          selected: provider.selectedAnswer == index,
                          onTap: () {
                            provider.selectAnswer(index);
                          },
                        );
                      }),

                      const SizedBox(height: 15),

                      const MentorTipCard(
                        tip:
                            "Think about how memory consolidation works in the hippocampus.",
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 🚀 Button (ثابت تحت)
                PurpleButton(
                  title: "Next Question",
                  onPressed: () {
                    provider.nextQuestion();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
