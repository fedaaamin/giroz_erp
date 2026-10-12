import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filtter/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_sheet.dart';

Future<LeadAdvancedFilters?> showCrmAdvancedSearchSheet({
  required BuildContext context,
  required LeadAdvancedFilters initial,
}) {
  final cubit = context.read<CrmCubit>();
  return showModalBottomSheet<LeadAdvancedFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: CrmAdvancedSearchSheet(initial: initial),
    ),
  );
}
