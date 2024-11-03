import 'package:flutter/material.dart';
import 'package:payment_app/constants/color_constants.dart';
import 'package:payment_app/constants/nav_constants.dart';
import 'package:payment_app/constants/widgets/button_widget.dart';
import 'package:payment_app/screens/onboarding/signin1.dart';
import 'package:payment_app/screens/onboarding/signup1.dart';

class LoginOrRegister extends StatefulWidget {
  const LoginOrRegister({super.key});

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  bool showLoginPage = true;

  //Toggle between the two pages

  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    double cWidth = MediaQuery.of(context).size.width * 0.8;
    Size size = MediaQuery.of(context).size;

// Obtain the height of the keyboard using MediaQuery
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    // Calculate the available screen height
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
            child: Center(
                child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                height: 150,
              ),
              //Logo

              Image.asset(
                'assets/images/logo.png',
                height: 200,
                width: 200,
              ),
              //Welcome back message
              const Text(
                "Welcome to payton!",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(
                height: 8,
              ),
              //email textfield,
              Expanded(
                child: Text(
                  "Join the payton community today and simplify your bills and subscriptions. To start your journey, please create a new account or sign in to your existing account",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w100,
                      color: Theme.of(context).colorScheme.primary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              GestureDetector(
                onTap: () => nextScreen(context, SignUpScreen()),
                //onTap: () => nextScreen(context, const SignUp()),
                child: ButtonWidget(
                  text: "Sign Up",
                  textColor: Theme.of(context).colorScheme.primary,
                  buttonColor: purpleButton,
                ),
              ),

              const SizedBox(
                height: 8,
              ),

              //sign in button
              GestureDetector(
                onTap: () => nextScreen(context, SignInScreen()),
                child: ButtonWidget(
                  text: "Sign In",
                  textColor: Theme.of(context).colorScheme.primary,
                  buttonColor: transBackground,
                  border: Border.all(color: purpleButton, width: 1),
                ),
              ),
              const SizedBox(
                height: 15,
              ),
              //not a member? registration page
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      "By creating an account or signing in, you have agreed to our terms and conditions.",
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.secondary),
                    ),
                  ),
                ],
              )
            ],
          ),
        ))));
  }
}
