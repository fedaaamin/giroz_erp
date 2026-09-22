import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_status_style.dart';

class SalesDocumentStatusBadge extends StatelessWidget {
  const SalesDocumentStatusBadge({
    super.key,
    required this.label,
    required this.style,
    this.glowShadow = false,
  });

  final String label;
  final SalesDocumentStatusStyle style;
  final bool glowShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: style.border),
        boxShadow: glowShadow
            ? [
                BoxShadow(
                  color: style.fg.withValues(alpha: 0.12),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: style.fg,
        ),
      ),
    );
  }
}
