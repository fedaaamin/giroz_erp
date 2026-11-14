import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employees_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employees_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employees/hr_employee_filter_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'hr_employee_filter_result.dart';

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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : Colors.white;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: BlocBuilder<EmployeesCubit, EmployeesState>(
            builder: (context, state) {
              final departmentId = _safeId(
                state.lookups.departments,
                _departmentId,
              );
              final positionId = _safeId(
                state.lookups.positions,
                _positionId,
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.filters,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? scheme.onSurface
                                    : AppColors.onSurface,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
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
                        onDepartmentChanged: (v) =>
                            setState(() => _departmentId = v),
                        onPositionChanged: (v) =>
                            setState(() => _positionId = v),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

int? _safeId(List<HrDashboardIdName> items, int? id) {
  if (id == null) return null;
  for (final item in items) {
    if (item.id == id) return id;
  }
  return null;
}
