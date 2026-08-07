import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/screens/Auth/log_in_screen.dart';
import 'package:learnova/screens/Home/home_screen.dart';
import 'package:learnova/state_mangment/Auth/login_provider.dart';
import 'package:learnova/state_mangment/home_page/home_screen_state.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _SplashScreen();
  }
}

class _SplashScreen extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool start = false;
  bool up = false;
  late AudioPlayer audioPlayer;

  @override
  void initState() {
    super.initState();

    // حركة الشعار
    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        start = true;
      });
    });

    // حركة النص
    Future.delayed(Duration(milliseconds: 500), () {
      setState(() {
        up = true;
      });
    });

    // تشغيل الصوت بعد 3 ثوانٍ
    Future.delayed(Duration(seconds: 3), () {
      startAudio();
    });

    // فحص التوكن/الضيف والانتقال بعد 4 ثوانٍ
    Future.delayed(Duration(seconds: 4), () {
      _checkAuthAndNavigate();
    });
  }

  void startAudio() async {
    audioPlayer = AudioPlayer();
    await audioPlayer.play(AssetSource('audio/WelcomingAudio.wav'));
  }

  Future<void> _checkAuthAndNavigate() async {
    final token = await PrefHelper.getToken();
    final isGuest = await PrefHelper.isGuestMode();

    if (!mounted) return;

    if ((token != null && token.isNotEmpty) || isGuest) {
      // مستخدم مسجل أو ضيف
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
      // لا يوجد توكن ولا وضع ضيف
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => LoginProvider(),
            child: const LogInScreen(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          child: ListView(
            children: [
              SizedBox(height: 150),
              AnimatedContainer(
                height: start == false ? 1 : 500,
                width: start == false ? 1 : 400,
                duration: Duration(seconds: 3),
                child: Image.asset('assets/logo.png'),
              ),
            ],
          ),
        ),
        AnimatedAlign(
          alignment: up == false ? Alignment.bottomCenter : Alignment.center,
          duration: Duration(seconds: 2),
          child: Shimmer.fromColors(
            baseColor: const Color.fromARGB(255, 125, 78, 243),
            highlightColor: Colors.grey,
            child: Text(
              '                        Learn smarter,grow smarter',
              style: TextStyle(fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}
