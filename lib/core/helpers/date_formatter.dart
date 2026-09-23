import 'package:intl/intl.dart';

abstract final class AppDateFormatter {
  static String short(DateTime date, {String? locale}) {
    return DateFormat.yMMMd(locale).format(date);
  }

  static String dateTime(DateTime date, {String? locale}) {
    return DateFormat.yMMMd(locale).add_Hm().format(date);
  }
}
