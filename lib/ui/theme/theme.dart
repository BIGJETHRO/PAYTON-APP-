import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData lightMode = ThemeData(
    textTheme: TextTheme(
        displayLarge: GoogleFonts.instrumentSans(
            fontSize: 32, fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.instrumentSans(
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.instrumentSans(
          fontSize: 14,
        ),
        headlineSmall: GoogleFonts.instrumentSans(fontSize: 32)),
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      surface: Color.fromARGB(255, 169, 106, 246),
      primary: Colors.black,
      secondary: const Color.fromARGB(255, 73, 70, 70),
      tertiary: Color.fromARGB(255, 199, 188, 188),
      tertiaryContainer: Color.fromARGB(255, 223, 215, 215),
    ));

ThemeData darkMode = ThemeData(
    textTheme: TextTheme(
        displayLarge: GoogleFonts.instrumentSans(
            fontSize: 32, fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.instrumentSans(
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.instrumentSans(
          fontSize: 14,
        ),
        headlineSmall: GoogleFonts.instrumentSans(fontSize: 32)),
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      surface: Color.fromARGB(255, 169, 106, 246),
      primary: Colors.black,
      secondary: const Color.fromARGB(255, 73, 70, 70),
      tertiary: Color.fromARGB(255, 199, 188, 188),
      tertiaryContainer: Color.fromARGB(255, 223, 215, 215),
    ));
