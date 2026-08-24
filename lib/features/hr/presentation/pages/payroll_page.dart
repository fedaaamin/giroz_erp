import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/payroll_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class PayrollPage extends StatelessWidget {
  const PayrollPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<PayrollCubit, ListViewState<PayrollRecord>>(
      builder: (context, state) {
        final cubit = context.read<PayrollCubit>();
        return EntityListScaffold<PayrollRecord>(
          title: l10n.payroll,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: PayrollCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.localized(context).employeeName,
          subtitleBuilder: (item) =>
              '${item.period} • Net ${item.netPay.toStringAsFixed(2)} / Gross ${item.grossPay.toStringAsFixed(2)}',
          statusBuilder: (item) => item.localized(context).status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              PayrollRecord(
                id: id,
                employeeName: 'New Employee',
                period: '2026-08',
                grossPay: 7000,
                netPay: 6000,
                status: 'Pending',
              ),
            );
          },
          onItemTap: (item) {
            if (item.status == 'Pending') {
              cubit.update(item.copyWith(status: 'Paid'));
            }
          },
        );
      },
    );
  }
}
