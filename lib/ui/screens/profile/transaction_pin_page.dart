import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:payton/core/constants/nav_constants.dart';
import 'package:payton/providers/authen_provider.dart';
import 'package:payton/ui/screens/home/main_page.dart';

import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';


class TransactionPinPage extends ConsumerStatefulWidget {
  const TransactionPinPage({super.key});

  @override
  ConsumerState<TransactionPinPage> createState() => _TransactionPinPageState();
}

class _TransactionPinPageState extends ConsumerState<TransactionPinPage> {
  final _formKey = GlobalKey<FormState>();

  final _oldPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  bool _isLoading = false;

  String? _pinValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }

    if (value.length != 4) {
      return 'Password must be at 4 characters long';
    }

    // If all conditions are met, return null
    return null;
  }

  String? _confirmPinValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }

    if (value.length != 4) {
      return 'Password must be at 4 characters long';
    }

    if (value != _newPinController.text) {
      return "Pin does  not match";
    }
    // If all conditions are met, return null
    return null;
  }

// Function to handle registration and make use of the provider
  Future<void> _updateTransactionPin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Call the registerUser function using the authProvider
        final body = {
          "new_pin": _newPinController.text,
          "old_pin": _oldPinController.text
        };

        final result = await ref
            .read(authProvider.notifier)
            .updateTransactionPin(body, ref);

        if (result.success) {


          _showSuccessPopup(context, result.message);
          nextScreenReplace(context, MainPage());

        } else {

          _showErrorPopup(context, result.message);
        }
      } catch (e) {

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "Transaction Pin",
          style: GoogleFonts.instrumentSans(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context); // Pops the current page
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0), // Add padding for better sizing
            child: SvgPicture.asset(
              "assets/images/out-back.svg",
              width: 24, // Adjust width as needed
              height: 24, // Adjust height as needed
              fit: BoxFit.contain,
              matchTextDirection: true,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 16.0),
                      TextFormField(
                        controller: _oldPinController,
                        decoration: InputDecoration(
                          labelText: 'Old Pin',
                          floatingLabelStyle:
                              TextStyle(color: Color(0xFF646464)),
                          suffixIcon: Icon(FluentIcons.lock_closed_16_regular,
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
                        validator: _pinValidator,
                      ),
                      const SizedBox(height: 16.0),
                      TextFormField(
                        controller: _newPinController,
                        decoration: InputDecoration(
                          labelText: 'New Pin',
                          floatingLabelStyle:
                              TextStyle(color: Color(0xFF646464)),
                          suffixIcon: Icon(FluentIcons.lock_closed_16_regular,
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
                        validator: _pinValidator,
                      ),
                      const SizedBox(height: 16.0),
                      TextFormField(
                        controller: _confirmPinController,
                        decoration: InputDecoration(
                          labelText: 'Confirm New Pin',
                          floatingLabelStyle:
                              TextStyle(color: Color(0xFF646464)),
                          suffixIcon: Icon(FluentIcons.lock_closed_16_regular,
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
                        validator: _confirmPinValidator,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: _isLoading
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: _updateTransactionPin,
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
                                  "Change Pin",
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
