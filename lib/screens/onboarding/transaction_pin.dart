import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:payton/screens/home/main_page.dart';
import 'package:payton/screens/onboarding/authen_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:payton/screens/onboarding/bank_details.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart'; // Import Riverpod for providers

class TransactionPinScreen extends StatefulWidget {
  const TransactionPinScreen({super.key});

  @override
  _TransactionPinScreenState createState() => _TransactionPinScreenState();
}

class _TransactionPinScreenState extends State<TransactionPinScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onPrimary,
      body: LogoWithTitle(
        title: 'Create Transaction Pin',
        subText: "Secure Your Transactions",
        children: [
          // Access the userData using 'widget.userData'

          SizedBox(height: MediaQuery.of(context).size.height * 0.04),
          // OTP Form
          PinForm(), // Pass userData to OtpForm
        ],
      ),
    );
  }
}

class PinForm extends StatefulWidget {
  const PinForm({super.key});

  @override
  _PinFormState createState() => _PinFormState();
}

class _PinFormState extends State<PinForm> {
  final _formKey = GlobalKey<FormState>();
  final List<TextInputFormatter> otpTextInputFormatters = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(1),
  ];
  bool _isLoading = false;

  late FocusNode _pin1Node;
  late FocusNode _pin2Node;
  late FocusNode _pin3Node;
  late FocusNode _pin4Node;

  String? _pin1;
  String? _pin2;
  String? _pin3;
  String? _pin4;

  @override
  void initState() {
    super.initState();
    _pin1Node = FocusNode();
    _pin2Node = FocusNode();
    _pin3Node = FocusNode();
    _pin4Node = FocusNode();
  }

  @override
  void dispose() {
    _pin1Node.dispose();
    _pin2Node.dispose();
    _pin3Node.dispose();
    _pin4Node.dispose();
    super.dispose();
  }

  // Function to concatenate OTP digits
  String getOtp() {
    return (_pin1 ?? '') + (_pin2 ?? '') + (_pin3 ?? '') + (_pin4 ?? '');
  }

  // Function to validate OTP and send to verifyEmail provider
  Future<void> _verifyOtp(WidgetRef ref) async {
    setState(() {
      _isLoading = true;
    });
    String otp = getOtp();

    if (otp.length != 4) {
      _showErrorPopup(context, "OTP must be exactly 4 digits.");
      return;
    }

    try {
      final Map<String, dynamic> data = {"transaction_pin": otp};
      // Call verifyEmail provider to verify the OTP
      SetTransactionResponse response =
          await ref.read(authProvider.notifier).setTransactionPin(data, ref);
      setState(() {
        _isLoading = false;
      });
      if (response.success) {
        _showSuccessPopup(context, "Pin Successfully Set");

        if (response.bankSet) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BankDetails(),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MainPage(),
            ),
          );
        }
        // OTP verification successful, navigate to the next screen

      } else {
        // Show error message from the API
        _showErrorPopup(context, response.message);
      }
    } catch (e) {
      print(e);
      // Handle any unexpected error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OtpTextFormField(
                  focusNode: _pin1Node,
                  onChanged: (value) {
                    _pin1 = value;
                    if (value.length == 1) _pin2Node.requestFocus();
                  },
                  onSaved: (pin) {
                    _pin1 = pin;
                  },
                  autofocus: true,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: OtpTextFormField(
                  focusNode: _pin2Node,
                  onChanged: (value) {
                    _pin2 = value;
                    if (value.length == 1) _pin3Node.requestFocus();
                  },
                  onSaved: (pin) {
                    _pin2 = pin;
                  },
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: OtpTextFormField(
                  focusNode: _pin3Node,
                  onChanged: (value) {
                    _pin3 = value;
                    if (value.length == 1) _pin4Node.requestFocus();
                  },
                  onSaved: (pin) {
                    _pin3 = pin;
                  },
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: OtpTextFormField(
                  focusNode: _pin4Node,
                  onChanged: (value) {
                    _pin4 = value;
                    if (value.length == 1) _pin4Node.unfocus();
                  },
                  onSaved: (pin) {
                    _pin4 = pin;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          Consumer(builder: (context, ref, child) {
            return _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        _verifyOtp(ref); // Call the OTP verification function
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    child: const Text("Next"),
                  );
          }),
        ],
      ),
    );
  }
}

const InputDecoration otpInputDecoration = InputDecoration(
  filled: false,
  border: UnderlineInputBorder(),
  hintText: "",
);

class OtpTextFormField extends StatelessWidget {
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final FormFieldSetter<String>? onSaved;
  final bool autofocus;

  const OtpTextFormField(
      {Key? key,
      this.focusNode,
      this.onChanged,
      this.onSaved,
      this.autofocus = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      focusNode: focusNode,
      onChanged: onChanged,
      onSaved: onSaved,
      autofocus: autofocus,
      obscureText: true,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(1),
      ],
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      style: Theme.of(context).textTheme.headlineSmall,
      decoration: otpInputDecoration,
    );
  }
}

class LogoWithTitle extends StatelessWidget {
  final String title, subText;
  final List<Widget> children;

  const LogoWithTitle(
      {Key? key,
      required this.title,
      this.subText = '',
      required this.children})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: constraints.maxHeight * 0.1),
              Image.asset(
                'assets/images/micro logo.png',
                height: 100,
                width: 100,
              ),
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  subText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    height: 1.5,
                    color: Theme.of(context)
                        .textTheme
                        .bodyLarge!
                        .color!
                        .withOpacity(0.64),
                  ),
                ),
              ),
              ...children,
            ],
          ),
        );
      }),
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
