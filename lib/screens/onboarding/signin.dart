import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/screens/home/main_page.dart';
import 'package:payton/screens/onboarding/authen_provider.dart';
import 'package:payton/screens/onboarding/bank_details.dart';
import 'package:payton/screens/onboarding/forgot.dart';

import 'package:payton/screens/onboarding/signup.dart';
import 'package:payton/screens/onboarding/transaction_pin.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

import '../../constants/color_constants.dart';

class SignInScreen extends ConsumerStatefulWidget {
  SignInScreen({super.key});

  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final result = await ref
            .read(authProvider.notifier)
            .signInUser(_emailController.text, _passwordController.text, ref);

        if (result is UserDet) {
          showSuccessPopup(context, "Login Successful");
        

          // Navigate based on pin_set status
          if (!result.pin_set) {
            // Navigate to the set pin screen if pin is not set
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => TransactionPinScreen(),
              ),
            );
          } else if (!result.bank_set) {

            // Navigate to the set pin screen if pin is not set
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BankDetails(),
              ),
            );
          } else {
            // Only navigate to MainPage if pin is already set
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => MainPage(),
              ),
            );
          }
        } else if (result is String) {
          // Login failed, show error message
          _showErrorPopup(context, result);
        }
      } catch (e) {
        print(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email cannot be empty';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field cannot be empty';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onPrimary,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: constraints.maxHeight * 0.15),
                Image.asset(
                  'assets/images/micro logo.png',
                  height: 100,
                  width: 100,
                ),
                Text(
                  "Sign In",
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  "Continue your experience with us",
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.normal, color: greyColor),
                ),
                SizedBox(height: 30),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 16.0),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          floatingLabelStyle:
                              TextStyle(color: Color(0xFF646464)),
                          suffixIcon: Icon(FluentIcons.mail_32_regular,
                              color: Color(0xFF646464)),
                          fillColor: Colors.white,
                          filled: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.0 * 1.5, vertical: 16.0),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF646464), width: 1.0),
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF646464), width: 2.0),
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                          ),
                        ),
                        validator: _emailValidator,
                      ),
                      const SizedBox(height: 16.0),
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          floatingLabelStyle:
                              TextStyle(color: Color(0xFF646464)),
                          suffixIcon: Icon(FluentIcons.lock_closed_32_regular,
                              color: Color(0xFF646464)),
                          fillColor: Colors.white,
                          filled: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.0 * 1.5, vertical: 16.0),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF646464), width: 1.0),
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF646464), width: 2.0),
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                          ),
                        ),
                        obscureText: true,
                        validator: _requiredValidator,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ForgotScreen()),
                            );
                          },
                          child: Text.rich(
                            const TextSpan(
                              text: "Forgot Password?",
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .color!
                                      .withOpacity(1),
                                ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: _isLoading
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: _login,
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor:
                                      Theme.of(context).colorScheme.surface,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                child: Text(
                                  "Sign In",
                                  style: GoogleFonts.instrumentSans(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 24),
                                ),
                              ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SignUpScreen()),
                          );
                        },
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        child: Text.rich(
                          TextSpan(
                            text: "Click to ",
                            children: [
                              TextSpan(
                                text: "Register",
                                style: TextStyle(
                                    color: purpleColor,
                                    fontWeight: FontWeight.bold),
                              ),
                              TextSpan(
                                text: " if you don't have an account",
                                style: TextStyle(),
                              ),
                            ],
                          ),
                          style:
                              Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color!
                                        .withOpacity(0.64),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

void _showErrorPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.error(
      message: message,
    ),
  );
}

void showSuccessPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.success(
      message: message,
    ),
  );
}
