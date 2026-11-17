import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Shared loading / error / empty states for KPI lists.
class KpiListStateBody extends StatelessWidget {
  const KpiListStateBody({
    super.key,
    required this.isLoading,
    required this.hasError,
    required this.isEmpty,
    required this.onRetry,
    required this.child,
    this.errorMessage,
    this.emptyMessage,
  });

  final bool isLoading;
  final bool hasError;
  final bool isEmpty;
  final VoidCallback onRetry;
  final Widget child;
  final String? errorMessage;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (isLoading && isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hasError && isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage ?? l10n.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRetry,
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }
    if (isEmpty) {
      return Center(child: Text(emptyMessage ?? l10n.noKpisFound));
    }
    return child;
  }
}
