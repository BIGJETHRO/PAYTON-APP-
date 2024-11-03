import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:payment_app/api/firebase_api.dart';
import 'package:payment_app/screens/splash_screen.dart';
import 'package:payment_app/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // await Hive.initFlutter();
  // Hive..registerAdapter(UserModelAdapter());
  // WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  // await FirebaseApi().initNotifications();
  runApp(ProviderScope(
    child: MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(builder: (_, child) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const SplashScren(),
        theme: lightMode,
        darkTheme: darkMode,
        // routes: {
        //   '/homepage1': (context) => HomeScreen(),
        // },
      );
    });
  }
}
