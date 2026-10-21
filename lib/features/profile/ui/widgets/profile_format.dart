import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

const profileEmpty = '—';

String profileText(String value) {
  final text = value.trim();
  if (text.isEmpty) return profileEmpty;
  return text;
}

String profileDate(DateTime? date) {
  if (date == null) return profileEmpty;
  return DateFormat('MMM d, yyyy').format(date);
}

String profileMoney(double amount) => NumberFormat('#,##0.00').format(amount);

String profileFlag(bool value, AppLocalizations l10n) {
  return value ? l10n.yes : l10n.no;
}

String profileCount(int? value) {
  if (value == null) return profileEmpty;
  return '$value';
}
