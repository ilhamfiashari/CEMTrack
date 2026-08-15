import '../imports.dart';

TextStyle styleTextBlack({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: Colors.black87,
      decoration: decoration,
    );

TextStyle styleTextWhite({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: colorWhite,
      decoration: decoration,
    );

TextStyle styleTextRed({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: colorDanger,
      decoration: decoration,
    );

TextStyle styleTextBlue({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: colorInfo,
      decoration: decoration,
    );

TextStyle styleTextGreen({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: colorSuccess,
      decoration: decoration,
    );

TextStyle styleTextOrange({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: colorWarning,
      decoration: decoration,
    );

TextStyle styleTextPrimary({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: kPrimaryColor,
      decoration: decoration,
    );

TextStyle styleTextGrey({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: weight,
      color: Colors.grey,
      decoration: decoration,
    );
