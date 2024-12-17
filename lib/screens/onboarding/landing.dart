import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/constants/nav_constants.dart';
import 'package:payment_app/constants/widgets/button_widget.dart';
import 'package:payment_app/screens/onboarding/signin.dart';
import 'package:payment_app/screens/onboarding/signup.dart';
import "package:flutter_svg/flutter_svg.dart";

class LoginOrRegister extends StatefulWidget {
  const LoginOrRegister({super.key});

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  bool showLoginPage = true;

  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    double cWidth = MediaQuery.of(context).size.width * 0.8;
    Size size = MediaQuery.of(context).size;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Stack(
        children: [
          // Blur effect container
          Positioned(
            top: -250, // Position it partially off-screen
            right: -200,
            child: Container(
              width: 900,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.fromARGB(255, 1, 171, 255), // #01ABFF
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 450,
                  sigmaY: 450,
                ),
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 100),
                        const Text(
                          "Let's Get Started",
                          style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Your automated bill payment platform",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                              color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                    Image.asset(
                      'assets/images/phone.png',
                      height: 400,
                      width: 400,
                    ),
                    const SizedBox(height: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => nextScreen(context, SignUpScreen()),
                          child: ButtonWidget(
                            text: "Sign Up",
                            textColor: Theme.of(context).colorScheme.surface,
                            buttonColor: Colors.white,
                            radius: 10,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => nextScreen(context, SignInScreen()),
                          child: ButtonWidget(
                            text: "Sign In",
                            textColor: Colors.white,
                            buttonColor: transBackground,
                            border: Border.all(color: Colors.white, width: 1),
                            radius: 10,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                "By creating an account or signing in, you have agreed to our terms and conditions.",
                                style: TextStyle(
                                    fontSize: 12, color: Colors.white),
                              ),
                            ),
                          ],
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
