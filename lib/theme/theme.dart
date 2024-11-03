import 'package:flutter/material.dart';

ThemeData lightMode = ThemeData(
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      surface: Color(0xFFFFFFFF),
      primary: Colors.black,
      secondary: const Color.fromARGB(255, 73, 70, 70),
      tertiary: Color.fromARGB(255, 199, 188, 188),
      tertiaryContainer: Color.fromARGB(255, 223, 215, 215),
    ));

ThemeData darkMode = ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      surface: Color.fromARGB(221, 22, 22, 22),
      primary: Color.fromARGB(255, 255, 255, 255),
      secondary: Colors.white24,
      tertiary: Color.fromARGB(157, 161, 154, 154),
      tertiaryContainer: Color.fromARGB(157, 48, 40, 40),
    ));
