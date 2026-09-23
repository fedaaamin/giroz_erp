import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_channel.dart';

InputDecoration crmAdvancedSearchFieldDeco({
  required String hint,
  required ColorScheme scheme,
  required bool isDark,
}) {
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}

String crmAdvancedSearchChannelLabel(LeadSourceChannel channel) {
  return channel.label;
}
