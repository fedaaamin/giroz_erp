import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_record.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/dashboard/kpi_form_controls.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class KpiAddSheet extends StatefulWidget {
  const KpiAddSheet({super.key});

  @override
  State<KpiAddSheet> createState() => _KpiAddSheetState();
}

class _KpiAddSheetState extends State<KpiAddSheet> {
  DateTime? _start;
  DateTime? _end;
  String _targetType = 'Employee';
  String _statusLabel = 'Pending';
  final _valueCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void dispose() {
    _valueCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (start ? _start : _end) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  void _save() {
    final start = _start ?? DateTime.now();
    final end = _end ?? start.add(const Duration(days: 7));
    final score = int.tryParse(_valueCtrl.text.trim());
    final status = switch (_statusLabel) {
      'Confirmed' => KpiStatus.confirmed,
      'In Progress' => KpiStatus.pendingEmployee,
      _ => KpiStatus.pendingManager,
    };
    Navigator.pop(
      context,
      KpiRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startDate: start,
        endDate: end,
        status: status,
        targetType: _targetType,
        description: _descCtrl.text.trim(),
        employeeScore: _targetType == 'Employee' ? score : null,
        managerScore: _targetType == 'Manager' ? score : null,
        total: _targetType == 'Department' ? score : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final fmt = DateFormat('yyyy-MM-dd');

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.addNewKpi,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: KpiDateField(
                            label: l10n.startDate,
                            value: _start == null ? null : fmt.format(_start!),
                            onTap: () => _pick(start: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: KpiDateField(
                            label: l10n.endDate,
                            value: _end == null ? null : fmt.format(_end!),
                            onTap: () => _pick(start: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    KpiDropdownField<String>(
                      label: l10n.targetType,
                      value: _targetType,
                      items: [
                        ('Employee', l10n.employee),
                        ('Manager', l10n.manager),
                        ('Department', l10n.department),
                      ],
                      onChanged: (v) =>
                          setState(() => _targetType = v ?? 'Employee'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.targetValue,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _valueCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: l10n.enterValue,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    KpiDropdownField<String>(
                      label: l10n.status,
                      value: _statusLabel,
                      items: [
                        ('Pending', l10n.pending),
                        ('Confirmed', l10n.confirmed),
                        ('In Progress', l10n.inProgress),
                      ],
                      onChanged: (v) =>
                          setState(() => _statusLabel = v ?? 'Pending'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.descriptionLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _descCtrl,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: l10n.enterKpiDescription,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: isDark
                    ? scheme.surfaceContainerLow
                    : const Color(0xFFEFF4FF),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          l10n.cancel,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          l10n.saveKpi,
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
