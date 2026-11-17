import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Shared "Created on: …" line for request cards.
class RequestCreatedOnLine extends StatelessWidget {
  const RequestCreatedOnLine({
    super.key,
    required this.dateLabel,
    this.fontSize = 10,
  });

  final String dateLabel;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (dateLabel.trim().isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Text(
      '${l10n.createdOn}: $dateLabel',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
