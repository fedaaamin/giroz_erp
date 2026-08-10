import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/attendance_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<AttendanceCubit, ListViewState<Attendance>>(
      builder: (context, state) {
        final cubit = context.read<AttendanceCubit>();
        return EntityListScaffold<Attendance>(
          title: l10n.attendance,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: AttendanceCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.employeeName,
          subtitleBuilder: (item) =>
              '${AppDateFormatter.short(item.date, locale: locale)} • In ${item.checkIn}${item.checkOut == null ? '' : ' • Out ${item.checkOut}'}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Attendance(
                id: id,
                employeeName: 'New Employee',
                date: DateTime.now(),
                checkIn: '09:00',
                status: 'Present',
              ),
            );
          },
          onItemTap: (item) {
            if (item.checkOut == null) {
              cubit.update(item.copyWith(checkOut: '17:00', status: 'Present'));
            }
          },
        );
      },
    );
  }
}
