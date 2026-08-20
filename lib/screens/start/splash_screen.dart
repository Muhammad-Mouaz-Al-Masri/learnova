import 'package:flutter/material.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/screens/Home/home_screen.dart';
import 'package:learnova/screens/start/Welcome_Screens.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/home_page/home_screen_state.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool showLogo = false;
  bool showText = false;

  @override
  void initState() {
    super.initState();

    // ظهور وتكبير اللوغو
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;

      setState(() {
        showLogo = true;
      });
    });

    // ظهور النص بعد اللوغو
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;

      setState(() {
        showText = true;
      });
    });

    // الانتقال بعد انتهاء الأنيميشن
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;

      _checkAuthAndNavigate();
    });
  }

  Future<void> _checkAuthAndNavigate() async {
    final token = await PrefHelper.getToken();
    final isGuest = await PrefHelper.isGuestMode();

    if (!mounted) return;

    if ((token != null && token.isNotEmpty) || isGuest) {
      if (token != null && token.isNotEmpty) {
        try {
          final authProvider = context.read<AuthProvider>();
          await authProvider.loadUserFromStorage();
        } catch (e) {
          debugPrint('❌ Failed to load user from storage: $e');
        }
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => HomeScreenState(),
            child: const HomeScreen(),
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreens()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // =========================
            // LOGO
            // =========================
            // =========================
            // LOGO
            // =========================
            AnimatedScale(
              scale: showLogo ? 1.0 : 0.15,
              duration: const Duration(milliseconds: 1400),
              curve: Curves.easeOutBack,
              child: Image.asset(
                'assets/logo.png',
                width: 240,
                height: 240,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 5),

            // =========================
            // TEXT
            // =========================
            AnimatedOpacity(
              opacity: showText ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 900),
              child: AnimatedSlide(
                offset: showText ? Offset.zero : const Offset(0, 0.3),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                child: Shimmer.fromColors(
                  baseColor: const Color.fromARGB(255, 125, 78, 243),
                  highlightColor: Colors.white,
                  period: const Duration(milliseconds: 1800),
                  child: const Text(
                    'Learn smarter, grow smarter',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
