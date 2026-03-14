import 'package:flutter/material.dart';

class TTextFieldTheme {
  TTextFieldTheme._();

  static InputDecorationTheme lightInputDecorationTheme = InputDecorationTheme(
    errorMaxLines: 3,
    prefixIconColor: const Color.fromRGBO(139, 140, 137, 1.0),
    suffixIconColor: const Color.fromRGBO(139, 140, 137, 1.0),
    labelStyle: const TextStyle().copyWith(fontSize: 14, color: Colors.black),
    hintStyle: const TextStyle().copyWith(fontSize: 14, color: Colors.black),
    errorStyle: const TextStyle().copyWith(fontStyle: FontStyle.normal),
    floatingLabelStyle: const TextStyle().copyWith(color: Colors.black.withOpacity(0.8)),
    border: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 1, color: Color.fromRGBO(139, 140, 137, 1.0)),
    ),
    enabledBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 1, color: Color.fromRGBO(139, 140, 137, 1.0)),
    ),
    focusedBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 1, color: Colors.black12),
    ),
    errorBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 1, color: Colors.red),
    ),
    focusedErrorBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 2, color: Colors.orange),
    ),
  );

  static InputDecorationTheme darkInputDecorationTheme = InputDecorationTheme(
    errorMaxLines: 3,
    prefixIconColor: const Color.fromRGBO(160, 160, 160, 1.0),
    suffixIconColor: const Color.fromRGBO(160, 160, 160, 1.0),
    labelStyle: const TextStyle().copyWith(fontSize: 14, color: Colors.white.withOpacity(0.7)),
    hintStyle: const TextStyle().copyWith(fontSize: 14, color: Colors.white.withOpacity(0.5)),
    errorStyle: const TextStyle().copyWith(fontStyle: FontStyle.normal, color: const Color.fromRGBO(244, 67, 54, 1.0)),
    floatingLabelStyle: const TextStyle().copyWith(color: const Color.fromRGBO(66, 133, 244, 1.0)),
    border: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 1, color: Color.fromRGBO(80, 80, 80, 1.0)),
    ),
    enabledBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 1, color: Color.fromRGBO(80, 80, 80, 1.0)),
    ),
    focusedBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 2, color: Color.fromRGBO(66, 133, 244, 1.0)),
    ),
    errorBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 1, color: Color.fromRGBO(244, 67, 54, 1.0)),
    ),
    focusedErrorBorder: const OutlineInputBorder().copyWith(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(width: 2, color: Color.fromRGBO(255, 152, 0, 1.0)),
    ),
  );
}