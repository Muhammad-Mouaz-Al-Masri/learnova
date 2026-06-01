import 'package:flutter/material.dart';
import 'package:learnova/screens/exam/quiz_overview.dart';
import 'package:provider/provider.dart';

import 'package:learnova/screens/start/splash_screen.dart';
import 'package:learnova/statemangment/providers/certification_provider.dart';
import 'package:learnova/theme/theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CertificationProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        title: 'Learnova',

        theme: AppTheme.lightTheme,

        darkTheme: AppTheme.darkTheme,

        themeMode: ThemeMode.light,

        home: const QuizOverview(),
      ),
    );
  }
}