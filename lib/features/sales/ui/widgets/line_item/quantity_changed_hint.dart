import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuantityChangedHint extends StatelessWidget {
  const QuantityChangedHint({
    super.key,
    required this.fromQuantity,
    required this.toQuantity,
  });

  final String? fromQuantity;
  final String? toQuantity;

  @override
  Widget build(BuildContext context) {
    final from = fromQuantity?.trim() ?? '';
    final to = toQuantity?.trim() ?? '';
    if (from.isEmpty || to.isEmpty || from == to) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        AppLocalizations.of(context).quantityChangedFromTo(from, to),
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
