// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

const kPrimaryColor = Color(0xFF4634E8);
const kSecondaryColor = Color(0xFF6A82FB);
const kScaffoldColor = Colors.white;

const colorBlack = Color(0xFF292929);
const colorBlackSolid = Color(0xFF121212);

const colorWhite = Colors.white;

const colorSuccess = Color(0XFF00ab55);
const colorDanger = Color(0XFFe7515a);
const colorWarning = Color(0XFFe2a03f);
const colorInfo = Color(0XFF2196f3);

MaterialColor getPrimarySwatch() {
  const color = kPrimaryColor;

  List strengths = <double>[.05];
  Map<int, Color> swatch = {};
  final int r = color.red, g = color.green, b = color.blue;

  for (int i = 1; i < 10; i++) {
    strengths.add(0.1 * i);
  }
  for (var strength in strengths) {
    final double ds = 0.5 - strength;
    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  }

  return MaterialColor(color.toARGB32(), swatch);
}
