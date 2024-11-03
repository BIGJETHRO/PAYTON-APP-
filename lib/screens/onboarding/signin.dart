// import 'dart:developer';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:payment_app/constants/color_constants.dart';
// import 'package:payment_app/constants/error_strings.dart';
// import 'package:payment_app/constants/nav_constants.dart';
// import 'package:payment_app/constants/text_constants.dart';
// import 'package:payment_app/constants/widgets/app_loading.dart';
// import 'package:payment_app/constants/widgets/app_snackbar.dart';
// import 'package:payment_app/constants/widgets/button_widget.dart';
// import 'package:payment_app/constants/widgets/text_field_widget.dart';
// import 'package:payment_app/models/authentication/items/log_in_item.dart';
// import 'package:payment_app/screens/home/main_page.dart';
// import 'package:payment_app/services/local_auth_service.dart';
// import 'package:local_auth/local_auth.dart';
// import 'package:payment_app/state/authentication/auth_state.dart';
// import 'package:payment_app/providers/state_notifier_provider/auth_provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class SignIn extends ConsumerStatefulWidget {
//   const SignIn({super.key});

//   @override
//   ConsumerState<SignIn> createState() => _SignInState();
// }

// enum SupportState { unknown, supported, unSuppported }

// class _SignInState extends ConsumerState<SignIn> {
//   TextEditingController emailController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   late SharedPreferences prefs;

//   final LocalAuthentication auth = LocalAuthentication();
//   //SupportState supportState = SupportState.unknown;
//   List<BiometricType>? availableBiometrics;

//   // @override
//   // void initState() {
//   //   auth.isDeviceSupported().then((bool isSupported) => setState(() =>
//   //       supportState =
//   //           isSupported ? SupportState.supported : SupportState.unSuppported));
//   //   super.initState();
//   // }

//   // Future<void> checkBiometric() async {
//   //   late bool canCheckBiometric;
//   //   try {
//   //     canCheckBiometric = await auth.canCheckBiometrics;
//   //     print("Biometrics supported $canCheckBiometric");
//   //   } on PlatformException catch (e) {
//   //     print(e);
//   //     canCheckBiometric = false;
//   //   }
//   // }

//   // Future<void> getAvailableBiometrics() async {
//   //   late List<BiometricType> biometricTypes;
//   //   try {
//   //     biometricTypes = await auth.getAvailableBiometrics();
//   //     print("supported biometrics $biometricTypes");
//   //   } on PlatformException catch (e) {
//   //     print(e);
//   //   }

//   //   if (!mounted) {
//   //     return;
//   //   }
//   //   setState(() {
//   //     availableBiometrics = biometricTypes;
//   //   });
//   // }

//   Future<void> authenticateWithBiometrics() async {
//     try {
//       final authenticated = await auth.authenticate(
//           localizedReason: 'Authenticate with fingerprint or Face ID',
//           options: const AuthenticationOptions(
//             stickyAuth: true,
//             biometricOnly: true,
//           ));

//       if (!mounted) {
//         return;
//       }

//       if (authenticated) {
//         if (emailController.text.isEmpty && passwordController.text.isEmpty) {
//           AppSnackbar errorToast = AppSnackbar(context);
//           errorToast.showToast(text: "Login Unsuccessful");
//           return;
//         }
//         Navigator.push(
//             context, MaterialPageRoute(builder: (context) => const MainPage()));
//       }
//     } on PlatformException catch (e) {
//       print(e);
//       return;
//     }
//   }

//   Future<void> login() async {
// // Initialize shared preferences
//     prefs = await SharedPreferences.getInstance();
//     String email = emailController.text.trim();
//     String password = passwordController.text.trim();

//     // Saving a string value
//     prefs.setString('email', email);
//     prefs.setString('password', password);

//     if (emailController.text.isEmpty && passwordController.text.isEmpty) {
//       return;
//     }

//     ref.read(loginNotifierProvider.notifier).login(
//         data: LogInItem(
//           email: emailController.text.trim(),
//           password: passwordController.text.trim(),
//         ),
//         context: context);
//     log("Seen Area");
//   }

//   @override
//   Widget build(BuildContext context) {
//     final state = ref.watch(loginNotifierProvider);
//     log(state.runtimeType.toString());
//     if (state is LoginSuccessState) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         AppSnackbar errorToast = AppSnackbar(context);
//         errorToast.showToast(text: "Login Successful");
//         ref.read(loginNotifierProvider.notifier).resetState();
//         nextScreen(context, MainPage());
//       });
//     } else if (state is LoginFailureState) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         ref.read(loginNotifierProvider.notifier).resetState();
//         AppSnackbar errorToast = AppSnackbar(context, isError: true);
//         errorToast.showToast(
//           text: state.failure.message,
//         );
//       });
//     }
//     return Scaffold(
//       body: Container(
//         padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 20.sp),
//         color: Theme.of(context).colorScheme.surface,
//         height: double.infinity,
//         child: Column(
//           children: [
//             Padding(
//               padding: EdgeInsets.only(top: 40.sp),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   ProjectText(
//                     fontSize: 12.sp,
//                     text: "Email",
//                     textColor: grayBorder,
//                   ),
//                   SizedBox(height: 4.sp),
//                   TextFieldBox(
//                     hintText: "johndoe@example.com",
//                     controller: emailController,
//                     height: 50.sp,
//                     hintStyle: TextStyle(color: grayBorder, fontSize: 13.sp),
//                   ),
//                 ],
//               ),
//             ),
//             Padding(
//               padding: EdgeInsets.only(top: 30.sp),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   ProjectText(
//                     fontSize: 12.sp,
//                     text: "Pin",
//                     textColor: grayBorder,
//                   ),
//                   SizedBox(height: 4.sp),
//                   TextFieldBox(
//                     hintText: "*****",
//                     height: 50.sp,
//                     controller: passwordController,
//                     obscureText: true,
//                     hintStyle: TextStyle(color: grayBorder, fontSize: 13.sp),
//                   ),
//                 ],
//               ),
//             ),
//             if (state is LoginLoadingState) ...[
//               Padding(
//                 padding: EdgeInsets.only(top: 50.sp),
//                 child: const AppLoadingButton(
//                   text: "Logining...",
//                 ),
//               ),
//             ] else ...[
//               GestureDetector(
//                 onTap: () {
//                   AppSnackbar errorToast =
//                       AppSnackbar(context, isError: true, height: 50);
//                   errorToast.showToast(
//                     text: ErrorStrings.tandcerror,
//                   );
//                 },
//                 child: GestureDetector(
//                   onTap: () => login(),
//                   child: Padding(
//                     padding: EdgeInsets.all(50.sp),
//                     child: ButtonWidget(
//                       buttonColor: purpleButton,
//                       text: "Login",
//                       textColor: whiteText,
//                     ),
//                   ),
//                 ),
//               )
//             ],
//             // IconButton(
//             //   icon: ImageIcon(
//             //     AssetImage('assets/images/finger.png'),
//             //     // Replace with your image path
//             //     color: null, // Don't apply any color to the image
//             //   ),
//             //   iconSize: 40,
//             //   onPressed: () => authenticateWithBiometrics(),
//             // ),
//             GestureDetector(
//               child: Padding(
//                 padding: EdgeInsets.only(top: 20.sp),
//                 child: ProjectText(
//                   fontSize: 14.sp,
//                   text: "Forgot password?",
//                   textColor: grayBorder,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
