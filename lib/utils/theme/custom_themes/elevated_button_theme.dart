import 'package:flutter/material.dart';

class TElevatedButtonTheme {
  TElevatedButtonTheme._();

  /// light theme
  static final lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      foregroundColor: Colors.white,
      backgroundColor: const Color.fromRGBO(34, 99, 204, 1.0),
      disabledForegroundColor: const Color.fromRGBO(139, 140, 137, 1.0),
      disabledBackgroundColor: const Color.fromRGBO(139, 140, 137, 1.0),
      side: const BorderSide(color: Color.fromRGBO(34, 99, 204, 1.0)),
      padding: const EdgeInsets.symmetric(vertical: 18),
      textStyle: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    )
  );

  /// -- dark theme
  static final darkElevatedButtonTheme = ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        foregroundColor: Colors.white,
        backgroundColor: const Color.fromRGBO(66, 133, 244, 1.0),
        disabledForegroundColor: const Color.fromRGBO(90, 90, 90, 1.0),
        disabledBackgroundColor: const Color.fromRGBO(60, 60, 60, 1.0),
        side: const BorderSide(color: Color.fromRGBO(66, 133, 244, 1.0)),
        padding: const EdgeInsets.symmetric(vertical: 18),
        textStyle: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
  );
}