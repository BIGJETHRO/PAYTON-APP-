import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:payton/screens/home/main_page.dart';
import 'package:payton/screens/onboarding/checker.dart';
import 'package:payton/screens/onboarding/signin.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    Future.delayed(Duration(seconds: 3), () {
      _checkTokenExpiration();
      // Navigator.of(context).pushReplacement(MaterialPageRoute(
      //   builder: (_) => const Pinner(),
      // ));
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    super.dispose();
  }

  void _checkTokenExpiration() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Save token
    final jwtToken = await prefs.getString('token');
    if (jwtToken == null || jwtToken.isEmpty) {
      _redirectToLoginPage();
      return;
    }

    try {
      final jwt = JWT.decode(jwtToken);
      final expirationTime = jwt.payload['exp'];
      if (expirationTime != null &&
          DateTime.fromMillisecondsSinceEpoch(expirationTime * 1000)
              .isBefore(DateTime.now())) {
        _redirectToLoginPage();
      } else {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => const MainPage(),
        ));
      }
    } catch (e) {
      // In case the JWT is invalid or decoding fails, redirect to login
      _redirectToLoginPage();
    }
  }

  void _redirectToLoginPage() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => SignInScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/mini logo.png',
              height: 100,
              width: 300,
            ),
          ],
        ),
      ),
    );
  }
}
