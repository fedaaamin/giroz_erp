import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/employees_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/employees/hr_new_employee_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrNewEmployeeSheet extends StatefulWidget {
  const HrNewEmployeeSheet({super.key});

  @override
  State<HrNewEmployeeSheet> createState() => _HrNewEmployeeSheetState();
}

class _HrNewEmployeeSheetState extends State<HrNewEmployeeSheet> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _role = TextEditingController();
  String _department = EmployeesCubit.departments.first;
  String _status = 'Active';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _role.dispose();
    super.dispose();
  }

  String _deptLabel(String dept) => switch (dept) {
        'Engineering' => 'Engineering Dept.',
        'Sales' => 'Sales & Growth',
        'HR' => 'People & Culture',
        'Operations' => 'Global Operations',
        _ => '$dept Dept.',
      };

  void _submit() {
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty || email.isEmpty) return;
    final id =
        'NX-${(DateTime.now().millisecondsSinceEpoch % 9000 + 1000)}';
    Navigator.pop(
      context,
      Employee(
        id: id,
        name: name,
        department: _department,
        departmentLabel: _deptLabel(_department),
        position: _role.text.trim().isEmpty
            ? 'Specialist'
            : _role.text.trim(),
        email: email,
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        status: _status,
        hireDate: DateTime.now(),
        terminated: _status == 'Inactive',
        leaveTaken: 0,
        leaveBalance: 18,
      ),
    );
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
        child: SingleChildScrollView(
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
                      l10n.newEmployee,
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
              HrNewEmployeeForm(
                nameController: _name,
                emailController: _email,
                phoneController: _phone,
                roleController: _role,
                department: _department,
                status: _status,
                onDepartmentChanged: (v) => setState(() => _department = v),
                onStatusChanged: (v) => setState(() => _status = v),
                onCancel: () => Navigator.pop(context),
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
