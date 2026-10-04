import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/logic/cubit/my_attendance_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/my_attendance_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_date_filter_sheet.dart';


class HrMyAttendanceView extends StatelessWidget {
  const HrMyAttendanceView({super.key});

  static Future<void> openFilters(BuildContext context) async {
    final cubit = context.read<MyAttendanceCubit>();
    final state = cubit.state;
    final result = await showModalBottomSheet<HrDateFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => HrDateFilterSheet(
        startDate: state.startDate,
        endDate: state.endDate,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.reset) {
      await cubit.resetFilters();
      return;
    }
    await cubit.applyDateFilter(
      startDate: result.startDate,
      endDate: result.endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<MyAttendanceCubit, MyAttendanceState>(
      builder: (context, state) {
        final cubit = context.read<MyAttendanceCubit>();

        if (state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.hasError && state.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.errorMessage ?? l10n.errorGeneric),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: cubit.load,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        return AppPullRefresh(
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              if (state.startDate != null || state.endDate != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _rangeLabel(l10n, state.startDate, state.endDate),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (state.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text(
                      l10n.noResults,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...state.items.map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AttendanceCard(record: record),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _rangeLabel(
    AppLocalizations l10n,
    DateTime? start,
    DateTime? end,
  ) {
    final fmt = DateFormat('yyyy-MM-dd');
    final from = start == null ? '—' : fmt.format(start);
    final to = end == null ? '—' : fmt.format(end);
    return '${l10n.startDate}: $from  ·  ${l10n.endDate}: $to';
  }
}
