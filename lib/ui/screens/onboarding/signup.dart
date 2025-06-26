import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/core/constants/color_constants.dart';
import 'package:payton/core/constants/widgets/form_input.dart';

import 'package:payton/providers/authen_provider.dart';
import 'package:payton/ui/screens/onboarding/signin.dart';
import 'package:payton/ui/screens/onboarding/verify_email.dart';

import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  SignUpScreen({super.key});

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _isFormValid = false;

  void _validateForm() {
    setState(() {
      _isFormValid = _formKey.currentState?.validate() ?? false;
    });
  }

// Function to handle registration and make use of the provider
  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Call the registerUser function using the authProvider
        final result = await ref.read(authProvider.notifier).registerUser(
            _nameController.text,
            _emailController.text,
            _phoneController.text,
            _passwordController.text,
            ref);
        if (result is UserData) {
          _showSuccessPopup(context, "Account created Successfully");
          // Registration successful, navigate to the next screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VerificationScreen(userData: result),
            ),
          );
        } else if (result is String) {
          // Registration failed, show error message
          _showErrorPopup(context, result);
        }
      } catch (e) {
        // Handle any unexpected error that occurred during the registration process
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failure signin up. Check internet')),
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

    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm password cannot be empty';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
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
                SizedBox(height: constraints.maxHeight * 0.10),
                Image.asset(
                  'assets/images/micro logo.png',
                  height: 100,
                  width: 100,
                ),
                Text(
                  "Register",
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  "Create an account and start enjoying free bill payment",
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.normal, color: greyColor),
                ),
                SizedBox(height: 50),
                Form(
                  key: _formKey,
                  onChanged: _validateForm,
                  child: Column(
                    children: [
                      FormInput(
                        controller: _nameController,
                        label: "Full name",
                        validator: _requiredValidator,
                        suffixIcon: FluentIcons.person_32_regular,
                      ),
                      const SizedBox(height: 16.0),
                      FormInput(
                        controller: _emailController,
                        label: "Email",
                        validator: _emailValidator,
                        suffixIcon: FluentIcons.mail_32_regular,
                      ),
                      const SizedBox(height: 16.0),
                      FormInput(
                        controller: _phoneController,
                        label: "Phone Number",
                        validator: _requiredValidator,
                        suffixIcon: FluentIcons.call_32_regular,
                      ),
                      const SizedBox(height: 16.0),
                      FormInput(
                        controller: _passwordController,
                        label: "Password",
                        validator: _passwordValidator,
                        suffixIcon: FluentIcons.lock_closed_32_regular,
                        isPassword: true,
                      ),
                      const SizedBox(height: 16.0),
                      FormInput(
                        controller: _confirmPasswordController,
                        label: "Confirm Password",
                        validator: _confirmPasswordValidator,
                        suffixIcon: FluentIcons.lock_closed_32_regular,
                        isPassword: true,
                      ),
                      SizedBox(height: 40),
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: _isLoading
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: _isFormValid ? _register : null,
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: _isFormValid
                                      ? Theme.of(context).colorScheme.surface
                                      : Colors.grey,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                child: Text(
                                  "Sign Up",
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
                                builder: (context) => SignInScreen()),
                          );
                        },
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        child: Text.rich(
                          TextSpan(
                            text: "Click to ",
                            children: [
                              TextSpan(
                                text: "Sign In",
                                style: TextStyle(
                                    color: purpleColor,
                                    fontWeight: FontWeight.bold),
                              ),
                              TextSpan(
                                text: " if you already have an account",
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

void _showSuccessPopup(BuildContext context, String message) {
  showTopSnackBar(
    Overlay.of(context),
    CustomSnackBar.success(
      message: message,
    ),
  );
}
