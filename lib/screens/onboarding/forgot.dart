import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payment_app/screens/onboarding/authen_provider.dart';
import 'package:payment_app/screens/onboarding/signin.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class ForgotScreen extends ConsumerStatefulWidget {
  ForgotScreen({super.key});

  @override
  _ForgotScreenState createState() => _ForgotScreenState();
}

class _ForgotScreenState extends ConsumerState<ForgotScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isCodeSent = false;

// Function to handle registration and make use of the provider
  Future<void> _forgotPassword() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Call the registerUser function using the authProvider
        final result = await ref
            .read(authProvider.notifier)
            .recoverPassword(_emailController.text, ref);

        if (result == "200") {
          // Print user's fullname, email, and phone
          setState(() {
            _isCodeSent = true;
          });

          _showSuccessPopup(context, "Reset code sent");

          // Registration successful, navigate to the next screen
        } else {
          // Registration failed, show error message
          _showErrorPopup(context, result);
        }
      } catch (e) {
        // Handle any unexpected error that occurred during the registration process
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

  Future<void> _changePassword() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final Map<String, dynamic> data = {
          "email": _emailController.text,
          "password": _passwordController.text,
          "confirm_password": _confirmPasswordController.text,
          "token": _tokenController.text
        };
        // Call the registerUser function using the authProvider
        final result =
            await ref.read(authProvider.notifier).changePassword(data, ref);
        print(result);
        if (result == "200") {
          // Print user's fullname, email, and phone
          setState(() {
            _isCodeSent = true;
          });

          _showSuccessPopup(context, "Password successfully reset");
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => SignInScreen()));

          // Registration successful, navigate to the next screen
        } else {
          // Registration failed, show error message
          _showErrorPopup(context, result);
        }
      } catch (e) {
        // Handle any unexpected error that occurred during the registration process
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

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }

    // Check if the password is at least 7 characters long
    if (value.length < 7) {
      return 'Password must be at least 7 characters long';
    }

    // Check if the password contains at least one letter
    final hasLetter = RegExp(r'[A-Za-z]');
    if (!hasLetter.hasMatch(value)) {
      return 'Password must contain at least one letter';
    }

    // Check if the password contains at least one number
    final hasNumber = RegExp(r'[0-9]');
    if (!hasNumber.hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    if (value != _confirmPasswordController.text) {
      return "Password does  not match";
    }

    // If all conditions are met, return null
    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }

    // Check if the password is at least 7 characters long
    if (value.length < 7) {
      return 'Password must be at least 7 characters long';
    }

    if (value != _passwordController.text) {
      return "Password does  not match";
    }
    // If all conditions are met, return null
    return null;
  }

  String? _tokenValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Token cannot be empty';
    }

    // Check if the password is at least 7 characters long
    if (value.length != 4) {
      return 'Token must be at 4 characters long';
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
                SizedBox(height: constraints.maxHeight * 0.08),
                Image.asset(
                  'assets/images/micro logo.png',
                  height: 100,
                  width: 100,
                ),
                Text(
                  "Forgot Password",
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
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
                        readOnly: _isCodeSent,
                      ),
                      const SizedBox(height: 16.0),
                      if (_isCodeSent)
                        Column(
                          children: [
                            TextFormField(
                              controller: _tokenController,
                              decoration: InputDecoration(
                                labelText: 'OTP',
                                floatingLabelStyle:
                                    TextStyle(color: Color(0xFF646464)),
                                suffixIcon: Icon(
                                  FluentIcons.password_16_filled,
                                  color: Color(0xFF646464),
                                ),
                                fillColor: Colors.white,
                                filled: true,
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.0 * 1.5, vertical: 16.0),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xFF646464), width: 1.0),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xFF646464), width: 2.0),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5)),
                                ),
                              ),
                              validator: _tokenValidator,
                              readOnly: !_isCodeSent,
                            ),
                            const SizedBox(height: 16.0),
                            TextFormField(
                              controller: _passwordController,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                floatingLabelStyle:
                                    TextStyle(color: Color(0xFF646464)),
                                suffixIcon: Icon(
                                  FluentIcons.lock_closed_16_regular,
                                  color: Color(0xFF646464),
                                ),
                                fillColor: Colors.white,
                                filled: true,
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.0 * 1.5, vertical: 16.0),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xFF646464), width: 1.0),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xFF646464), width: 2.0),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5)),
                                ),
                              ),
                              validator: _passwordValidator,
                              readOnly: !_isCodeSent,
                            ),
                            const SizedBox(height: 16.0),
                            TextFormField(
                              controller: _confirmPasswordController,
                              decoration: InputDecoration(
                                labelText: 'Confirm Password',
                                floatingLabelStyle:
                                    TextStyle(color: Color(0xFF646464)),
                                suffixIcon: Icon(
                                  FluentIcons.mail_32_regular,
                                  color: Color(0xFF646464),
                                ),
                                fillColor: Colors.white,
                                filled: true,
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.0 * 1.5, vertical: 16.0),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xFF646464), width: 1.0),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xFF646464), width: 2.0),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5)),
                                ),
                              ),
                              validator: _confirmPasswordValidator,
                            ),
                          ],
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: _isLoading
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: _isCodeSent
                                    ? _changePassword
                                    : _forgotPassword,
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
                                  _isCodeSent
                                      ? "Change Password"
                                      : "Verify Email",
                                  style: GoogleFonts.instrumentSans(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 24,
                                  ),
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

void _showSuccessPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.success(
      message: message,
    ),
  );
}
