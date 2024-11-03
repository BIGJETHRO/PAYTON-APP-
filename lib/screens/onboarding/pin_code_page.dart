import 'dart:developer';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:payment_app/models/authentication/items/log_in_item.dart';
import 'package:payment_app/screens/onboarding/authen_provider.dart';
import 'package:payment_app/providers/state_notifier_provider/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

// class PinCodePage extends StatefulWidget {
//   @override
//   const PinCodePage({Key? key}) : super(key: key);
//   _PinCodePageState createState() => _PinCodePageState();
// }

// class _PinCodePageState extends State<PinCodePage> {
class PinPage extends ConsumerStatefulWidget {
  const PinPage({super.key});

  @override
  ConsumerState<PinPage> createState() => _PinPageState();
}

enum SupportState { unknown, supported, unSuppported }

class _PinPageState extends ConsumerState<PinPage> {
  @override
  void initState() {
    super.initState();
    AwesomeNotifications().initialize(
        "assets/images/logo.png",
        [
          NotificationChannel(
              channelKey: 'basic_channel',
              channelName: 'Basic Notification',
              channelDescription: 'the best notifications')
        ],
        debug: true);
  }

  bool _isLoading = false;
  final int pinLength = 5;
  late SharedPreferences prefs;
  List<String> pin = [];
  UserDet? user;

//   Future<void> _loginPinn(String pin) async {
// // Initialize shared preferences
//     setState(() {
//       _isLoading = true;
//     });

//     // bool value = await InternetCheck().internetConnectionHandler(context);

//     // if (!value) {
//     //   _showErrorPopup(context, "Slow Internet Detected");
//     //   setState(() {
//     //     _isLoading = false;
//     //   });
//     //   return;
//     // }

//     prefs = await SharedPreferences.getInstance();
//     String? email = prefs.getString('email');
//     String? password = prefs.getString('password');

//     if (email!.isEmpty && pin.isEmpty) {
//       return;
//     }

//     if (pin != password) {
//       _showErrorPopup(context, "Incorrect Pin");
//       setState(() {
//         _isLoading = false;
//       });
//       return;
//     }

//     ref.read(loginNotifierProvider.notifier).login(
//         data: LogInItem(
//           email: email.trim(),
//           password: pin.trim(),
//         ),
//         context: context);
//     log("Seen Area");

//     // _navigateToMainPage();

//     final state = ref.watch(loginNotifierProvider);
//     log(state.runtimeType.toString());
//     if (state is LoginSuccessState) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         _showSuccessPopup(context, "Login Successful");
//         ref.read(loginNotifierProvider.notifier).resetState();
//         nextScreen(context, MainPage());
//       });
//     } else if (state is LoginFailureState) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         setState(() {
//           _isLoading = false;
//         });
//         ref.read(loginNotifierProvider.notifier).resetState();
//         _showErrorPopup(context, state.failure.message);
//       });
//     }

//     // try {
//     //   // Wait for the provider's login function to complete
//     //   await ref.read(loginNotifierProvider.notifier).login(
//     //         data: LogInItem(
//     //           email: email.trim(),
//     //           password: pin.trim(),
//     //         ),
//     //         context: context,
//     //       );
//     //   log("Login successful");

//     //   // Navigate to the main page after login is successful
//     //   _navigateToMainPage();
//     // } catch (error) {
//     //   log("Login failed: $error");
//     //   _showErrorPopup(context, "Login failed. Please try again.");
//     // } finally {
//     //   setState(() {
//     //     _isLoading = false;
//     //   });
//     // }
//   }

  Future<void> _loginPinn(String pin) async {
    // Initialize shared preferences
    setState(() {
      _isLoading = true;
    });

    prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    String? password = prefs.getString('password');

    // Check if email or pin is empty
    if (email!.isEmpty || pin.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    // Check if the provided pin matches the stored password
    if (pin != password) {
      _showErrorPopup(context, "Incorrect Pin");
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // Await the login process
      await ref.read(loginNotifierProvider.notifier).login(
            data: LogInItem(
              email: email.trim(),
              password: pin.trim(),
            ),
            context: context,
          );

      log("Login successful");

      // Navigate to the main page after the login completes
      _navigateToMainPage();
    } catch (error) {
      // Handle error here if needed
      log("Login error: $error");
      _showErrorPopup(context, "Login failed");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onNumberTap(String number) {
    if (pin.length < pinLength) {
      setState(() {
        pin.add(number);
      });
    }
  }

  void _onDelete() {
    if (pin.isNotEmpty) {
      setState(() {
        pin.removeLast();
      });
    }
  }

  void _onGo() {
    if (pin.length == pinLength) {
      String enteredPin = pin.join();
      // Use the entered PIN for validation
      print('Entered PIN: $enteredPin');
      _loginPinn(enteredPin);
      // Perform your validation logic here
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //   body: SingleChildScrollView(
      // physics: NeverScrollableScrollPhysics(),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Login',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            if (_isLoading)
              SpinKitCircle(
                color: Color(0xFF722F37),
                size: 50.0,
              )
            else
              Icon(
                Icons.lock,
                size: 50.0,
                color: Color(0xFF722F37),
              ),
            SizedBox(height: 20),
            Text(
              'Please enter your Pin Code',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pinLength, (index) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: index < pin.length
                        ? Color(0xFF722F37)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Color(0xFF722F37), width: 2),
                  ),
                );
              }),
            ),
            SizedBox(height: 40),
            Expanded(
              child: GridView.builder(
                physics: NeverScrollableScrollPhysics(),
                itemCount: 12,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (context, index) {
                  if (index == 9) {
                    return IconButton(
                      icon: Icon(Icons.backspace),
                      onPressed: _onDelete,
                    );
                  } else if (index == 10) {
                    return _buildNumberButton('0');
                  } else if (index == 11) {
                    return IconButton(
                      icon: Icon(Icons.check_circle),
                      onPressed: _onGo,
                    );
                  } else {
                    return _buildNumberButton('${index + 1}');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return ElevatedButton(
      onPressed: () => _onNumberTap(number),
      child: Text(number, style: TextStyle(fontSize: 24)),
    );
  }

  void _navigateToMainPage() async {
    await Future.delayed(Duration(seconds: 5));
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(
    //       builder: (context) => MainPage(
    //             userDet: user!,
    //           )),
    // );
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
}
