import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/employees/hr_employee_filter_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'hr_employee_filter_result.dart';

class HrEmployeeFilterSheet extends StatefulWidget {
  const HrEmployeeFilterSheet({
    super.key,
    required this.initialQuery,
    this.department,
    this.position,
    this.contractType,
    required this.showTerminated,
  });

  final String initialQuery;
  final String? department;
  final String? position;
  final String? contractType;
  final bool showTerminated;

  @override
  State<HrEmployeeFilterSheet> createState() => _HrEmployeeFilterSheetState();
}

class _HrEmployeeFilterSheetState extends State<HrEmployeeFilterSheet> {
  late final TextEditingController _query;
  String? _department;
  String? _position;
  String? _contractType;
  late bool _showTerminated;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.initialQuery);
    _department = widget.department;
    _position = widget.position;
    _contractType = widget.contractType;
    _showTerminated = widget.showTerminated;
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
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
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
              HrEmployeeFilterForm(
                queryController: _query,
                department: _department,
                position: _position,
                contractType: _contractType,
                showTerminated: _showTerminated,
                onDepartmentChanged: (v) => setState(() => _department = v),
                onPositionChanged: (v) => setState(() => _position = v),
                onContractTypeChanged: (v) => setState(() => _contractType = v),
                onShowTerminatedChanged: (v) =>
                    setState(() => _showTerminated = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
