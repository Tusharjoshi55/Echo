import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData darkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: 'Inter',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(
          fontSize: 16,
          color: Color(0xFFEAEAEA), // near-white
          height: 1.5,
        ),
        bodyLarge: TextStyle(
          fontSize: 18,
          color: Color(0xFFF5F5F5),
          height: 1.6,
        ),
      ),
    );
  }

  // Dark but soft gradient
  static const LinearGradient backgroundGradient =
  LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0D1117),
      Color(0xFF161B22),
      Color(0xFF1F2933),
    ],
  );
}
