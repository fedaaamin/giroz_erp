import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_rows.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> showProfileAllDetailsDialog(
  BuildContext context, {
  required String title,
  required List<Widget> rows,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) =>
        ProfileAllDetailsDialog(title: title, rows: rows),
    transitionBuilder: _openTransition,
  );
}

Widget _openTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondary,
  Widget child,
) {
  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
  return FadeTransition(
    opacity: curved,
    child: ScaleTransition(
      scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
      child: child,
    ),
  );
}

class ProfileAllDetailsDialog extends StatelessWidget {
  const ProfileAllDetailsDialog({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(child: ProfileDetailRows(rows: rows)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
