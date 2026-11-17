import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/hr/data/models/employee/employee.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_details_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_employee_details_body.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EmployeeDetailsPage extends StatelessWidget {
  const EmployeeDetailsPage({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            HrModuleAppBar(
              title: employee.name.trim().isEmpty ? l10n.hr : employee.name,
              onHome: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: BlocBuilder<EmployeeDetailsCubit, EmployeeDetailsState>(
                builder: (context, state) {
                  if (state.isLoading && state.profile == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.hasError && state.profile == null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.errorMessage ?? l10n.errorGeneric),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () =>
                                context.read<EmployeeDetailsCubit>().reload(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    );
                  }
                  final profile = state.profile;
                  if (profile == null) {
                    return Center(child: Text(l10n.noResults));
                  }
                  return HrEmployeeDetailsBody(profile: profile);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
