import '../imports.dart';

// Catatan: warna di file ini sengaja TETAP hardcoded (tidak ikut
// menyesuaikan dark mode) meski dipakai di banyak tempat tanpa
// BuildContext. Sempat dicoba membuatnya reaktif terhadap ThemeCubit,
// tapi karena helper ini juga dipakai di dalam kartu/List Tile berlatar
// putih hardcoded (mis. ProfileCardWidget) yang sengaja belum diubah untuk
// dark mode, hasilnya malah teks putih-di-atas-putih (tidak kebaca) -
// regresi yang lebih luas daripada masalah semula (teks gelap di atas
// Scaffold gelap, yang hanya muncul di segelintir layar tanpa kartu).
// Menyesuaikan ini dengan aman butuh tahu latar di baliknya (context-aware),
// di luar cakupan dark mode saat ini yang scope-nya cuma chrome inti.

TextStyle styleTextBlack({
  double fontSize = 14,
  FontWeight weight = FontWeight.w400,
  TextDecoration decoration = TextDecoration.none,
}) =>
    TextStyle(
      fontFamily: kAppFontFamily,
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
    TextStyle(
      fontFamily: kAppFontFamily,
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
    TextStyle(
      fontFamily: kAppFontFamily,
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
    TextStyle(
      fontFamily: kAppFontFamily,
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
    TextStyle(
      fontFamily: kAppFontFamily,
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
    TextStyle(
      fontFamily: kAppFontFamily,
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
    TextStyle(
      fontFamily: kAppFontFamily,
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
    TextStyle(
      fontFamily: kAppFontFamily,
      fontSize: fontSize,
      fontWeight: weight,
      color: Colors.grey,
      decoration: decoration,
    );
