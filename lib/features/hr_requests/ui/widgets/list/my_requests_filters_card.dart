import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_ui.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class MyRequestsFiltersCard extends StatelessWidget {
  const MyRequestsFiltersCard({
    super.key,
    required this.state,
    required this.deco,
    this.category = HrRequestCategory.leave,
  });

  final MyRequestsState state;
  final InputDecoration deco;
  final HrRequestCategory category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<MyRequestsCubit>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('yyyy-MM-dd');

    Future<void> pickFrom() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: state.fromDate ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
      );
      if (picked == null) return;
      await cubit.applyFilters(
        fromDate: picked,
        statusId: state.filterStatusId,
        requestTypeId: state.filterRequestTypeId,
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: HrUi.glassCard(
        isDark: isDark,
        scheme: scheme,
        radius: HrUi.radiusMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.filters,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isDark ? scheme.onSurface : AppColors.secondary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: cubit.showAll,
                child: Text(
                  l10n.showAll,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: pickFrom,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: deco.copyWith(
                labelText: l10n.fromDate,
                suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
              ),
              child: Text(
                state.fromDate == null
                    ? l10n.selectDate
                    : dateFmt.format(state.fromDate!),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            key: ValueKey('status-${state.filterStatusId}'),
            initialValue: state.filterStatusId,
            decoration: deco.copyWith(labelText: l10n.status),
            items: [
              DropdownMenuItem<int?>(value: null, child: Text(l10n.all)),
              for (final s in state.statusOptions)
                DropdownMenuItem<int?>(value: s.id, child: Text(s.name)),
            ],
            onChanged: (v) {
              cubit.applyFilters(
                fromDate: state.fromDate,
                statusId: v,
                requestTypeId: state.filterRequestTypeId,
                clearStatus: v == null,
              );
            },
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final leaveIds = leaveTypeIdsFrom(state.requestTypes);
              final categoryTypes = typesForCategory(
                types: state.requestTypes,
                category: category,
                leaveTypeIds: leaveIds,
              );
              final selectedStillValid = state.filterRequestTypeId == null ||
                  categoryTypes.any((t) => t.id == state.filterRequestTypeId);
              return DropdownButtonFormField<int?>(
                key: ValueKey(
                  'type-${state.filterRequestTypeId}-'
                  '${category.name}-${categoryTypes.length}',
                ),
                initialValue:
                    selectedStillValid ? state.filterRequestTypeId : null,
                decoration: deco.copyWith(labelText: l10n.requestType),
                items: [
                  DropdownMenuItem<int?>(value: null, child: Text(l10n.all)),
                  for (final t in categoryTypes)
                    DropdownMenuItem<int?>(
                      value: t.id,
                      child: Text(t.name),
                    ),
                ],
                onChanged: (v) {
                  cubit.applyFilters(
                    fromDate: state.fromDate,
                    statusId: state.filterStatusId,
                    requestTypeId: v,
                    clearRequestType: v == null,
                  );
                },
              );
            },
          ),
          if (state.requestTypes.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              state.errorMessage ?? 'No request types from API',
              style: TextStyle(fontSize: 12, color: scheme.error),
            ),
            TextButton(
              onPressed: cubit.loadRequestTypes,
              child: Text(l10n.retry),
            ),
          ],
        ],
      ),
    );
  }
}
