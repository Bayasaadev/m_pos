import 'package:flutter/material.dart';

class AppTheme {
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkGray = Color(0xFF1E1E1E);
  static const Color primaryGreen = Color(0xFF21CDA8);

  // Font Families
  static const String textFont = 'TTCommons';
  static const String keypadFont = 'ZonaPro';

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: black,
      fontFamily: textFont, // Default font for the app
      
      appBarTheme: const AppBarTheme(
        backgroundColor: black,
        foregroundColor: white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: textFont,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: white,
        ),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkGray,
        selectedItemColor: white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontFamily: textFont),
        unselectedLabelStyle: TextStyle(fontFamily: textFont),
      ),

      tabBarTheme: const TabBarTheme(
        labelColor: white,
        unselectedLabelColor: Colors.grey,
        indicatorColor: white,
        labelStyle: TextStyle(
          fontFamily: textFont,
          fontWeight: FontWeight.bold,
          fontSize: 16, // Increased from default
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: textFont,
          fontSize: 16, // Increased from default
        ),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: textFont, color: white),
        displayMedium: TextStyle(fontFamily: textFont, color: white),
        bodyLarge: TextStyle(fontFamily: textFont, color: white),
        bodyMedium: TextStyle(fontFamily: textFont, color: white),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: white,
          foregroundColor: black,
          minimumSize: const Size(double.infinity, 60), // Increased height from 50
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontFamily: textFont,
            fontWeight: FontWeight.bold,
            fontSize: 18, // Added explicit larger font size
          ),
        ),
      ),
    );
  }

  // Keypad style helper
  static TextStyle get keypadTextStyle => const TextStyle(
    fontFamily: keypadFont,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static ButtonStyle get secondaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: primaryGreen,
    foregroundColor: white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    textStyle: const TextStyle(
      fontFamily: textFont,
      fontWeight: FontWeight.bold,
    ),
  );
}

