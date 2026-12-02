// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:giroz_erp/core/networking/api_exception.dart';

/// Always display Western digits (0-9), even when UI language is Arabic.
String westernDigits(String input) {
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buf = StringBuffer();
  for (final rune in input.runes) {
    final ch = String.fromCharCode(rune);
    final e = eastern.indexOf(ch);
    if (e >= 0) {
      buf.write(e);
      continue;
    }
    final p = persian.indexOf(ch);
    if (p >= 0) {
      buf.write(p);
      continue;
    }
    buf.write(ch);
  }
  return buf.toString();
}

bool get _isAr => (Intl.defaultLocale ?? 'ar').startsWith('ar');

class Money {
  static String format(num value) {
    final fmt = NumberFormat.currency(
      locale: 'en',
      symbol: _isAr ? 'ج.م' : 'EGP',
      decimalDigits: 2,
    );
    return westernDigits(fmt.format(value));
  }
}

class AppFormat {
  static String get _dateLocale => _isAr ? 'ar' : 'en';

  static String time(DateTime dt) =>
      westernDigits(DateFormat('HH:mm', _dateLocale).format(dt));

  static String date(DateTime dt) =>
      westernDigits(DateFormat('d MMMM yyyy', _dateLocale).format(dt));

  static String dateTime(DateTime dt) =>
      westernDigits(DateFormat('d MMM · HH:mm', _dateLocale).format(dt));

  static String km(num value) {
    final unit = _isAr ? 'كم' : 'km';
    return westernDigits('${value.toStringAsFixed(1)} $unit');
  }

  static String qty(num value) {
    if (value == value.roundToDouble())
      return westernDigits('${value.round()}');
    return westernDigits(value.toStringAsFixed(2));
  }
}

extension ContextX on BuildContext {
  void showError(Object error, {bool isAr = true}) {
    final message = error is String ? error : localizeError(error, isAr: isAr);
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFB42318),
      ),
    );
  }

  void showOk(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF0B7A56),
      ),
    );
  }
}

/// Prefer the ApiException message; otherwise strip common exception prefixes.
String localizeError(Object e, {required bool isAr}) {
  if (e is ApiException) return e.message;
  final s = e
      .toString()
      .replaceFirst('ApiException: ', '')
      .replaceFirst('Exception: ', '');
  return s;
}
