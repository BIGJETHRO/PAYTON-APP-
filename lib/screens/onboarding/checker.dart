import 'package:flutter/material.dart';
import 'package:payment_app/screens/onboarding/landing.dart';
import 'package:payment_app/screens/onboarding/signin1.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Pinner extends StatefulWidget {
  @override
  _PinnerState createState() => _PinnerState();
  const Pinner({super.key});
}

class _PinnerState extends State<Pinner> {
  @override
  void initState() {
    super.initState();
    _checkEmailStored();
  }

  Future<void> _checkEmailStored() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool emailStored = prefs.containsKey('email');

    if (emailStored) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SignInScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginOrRegister()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
