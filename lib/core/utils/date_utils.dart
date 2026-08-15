import 'package:intl/intl.dart';

class UtilsDate {
  static String formatFromMillis({
    required int millis,
    required String pattern,
  }) {
    final formattedDate = DateFormat(
      pattern,
      'id_ID',
    ).format(DateTime.fromMillisecondsSinceEpoch(millis));
    return formattedDate;
  }

  static String formatFromDate({
    required DateTime date,
    required String pattern,
  }) {
    final formattedDate = DateFormat(pattern, 'id_ID').format(date);
    return formattedDate;
  }

  static String formatFromString({
    required String dateString,
    required String oldPattern,
    required String newPattern,
  }) {
    final date = DateFormat(oldPattern).parse(dateString);
    final formattedDate = DateFormat(newPattern, 'id_ID').format(date);
    return formattedDate;
  }
}
