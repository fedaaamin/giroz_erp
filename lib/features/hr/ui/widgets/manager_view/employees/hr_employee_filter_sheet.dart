import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employees_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employees_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/employees/hr_employee_filter_form.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_safe_selected_id.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeFilterSheet extends StatefulWidget {
  const HrEmployeeFilterSheet({
    super.key,
    required this.initialQuery,
    this.departmentId,
    this.positionId,
  });

  final String initialQuery;
  final int? departmentId;
  final int? positionId;

  @override
  State<HrEmployeeFilterSheet> createState() => _HrEmployeeFilterSheetState();
}

class _HrEmployeeFilterSheetState extends State<HrEmployeeFilterSheet> {
  late final TextEditingController _query;
  int? _departmentId;
  int? _positionId;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.initialQuery);
    _departmentId = widget.departmentId;
    _positionId = widget.positionId;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return HrFilterSheetShell(
      title: l10n.filters,
      child: BlocBuilder<EmployeesCubit, EmployeesState>(
        builder: (context, state) {
          final departmentId = safeSelectedId(
            existingIds: state.lookups.departments.map(
              (department) => department.id,
            ),
            id: _departmentId,
          );
          final positionId = safeSelectedId(
            existingIds: state.lookups.positions.map((position) => position.id),
            id: _positionId,
          );

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.lookupsLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  HrEmployeeFilterForm(
                    lookups: state.lookups,
                    queryController: _query,
                    departmentId: departmentId,
                    positionId: positionId,
                    onDepartmentChanged: (value) =>
                        setState(() => _departmentId = value),
                    onPositionChanged: (value) =>
                        setState(() => _positionId = value),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
