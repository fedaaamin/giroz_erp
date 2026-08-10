import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/employees_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EmployeesPage extends StatelessWidget {
  const EmployeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<EmployeesCubit, ListViewState<Employee>>(
      builder: (context, state) {
        final cubit = context.read<EmployeesCubit>();
        return EntityListScaffold<Employee>(
          title: l10n.employees,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: EmployeesCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.name,
          subtitleBuilder: (item) =>
              '${item.position} • ${item.department} • ${item.email}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Employee(
                id: id,
                name: 'New Employee',
                department: 'Operations',
                position: 'Specialist',
                email: 'new_$id@giroz.com',
                status: 'Active',
                hireDate: DateTime.now(),
              ),
            );
          },
          onItemTap: (item) {
            final next = item.status == 'Active' ? 'On Leave' : 'Active';
            cubit.update(item.copyWith(status: next));
          },
        );
      },
    );
  }
}
