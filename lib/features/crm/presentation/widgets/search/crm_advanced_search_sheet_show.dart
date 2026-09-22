import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_sheet.dart';

Future<LeadAdvancedFilters?> showCrmAdvancedSearchSheet({
  required BuildContext context,
  required LeadAdvancedFilters initial,
  required List<Lead> leads,
}) {
  return showModalBottomSheet<LeadAdvancedFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => CrmAdvancedSearchSheet(
      initial: initial,
      leads: leads,
    ),
  );
}
