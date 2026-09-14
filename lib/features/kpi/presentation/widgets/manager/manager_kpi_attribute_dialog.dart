import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> showManagerKpiAttributeDialog({
  required BuildContext context,
  required ManagerKpiAttribute attribute,
  required bool canEdit,
  required Future<void> Function(ManagerKpiAttribute updated) onSave,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _AttributeDialog(
      attribute: attribute,
      canEdit: canEdit,
      onSave: onSave,
    ),
  );
}

class _AttributeDialog extends StatefulWidget {
  const _AttributeDialog({
    required this.attribute,
    required this.canEdit,
    required this.onSave,
  });

  final ManagerKpiAttribute attribute;
  final bool canEdit;
  final Future<void> Function(ManagerKpiAttribute updated) onSave;

  @override
  State<_AttributeDialog> createState() => _AttributeDialogState();
}

class _AttributeDialogState extends State<_AttributeDialog> {
  late final TextEditingController _mgrScore;
  late final TextEditingController _mgrPercent;
  late final TextEditingController _mgrComment;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.attribute;
    _mgrScore = TextEditingController(
      text: a.managerScore?.toString() ?? '',
    );
    _mgrPercent = TextEditingController(
      text: a.managerScorePercent?.toStringAsFixed(
            (a.managerScorePercent ?? 0) % 1 == 0 ? 0 : 3,
          ) ??
          '0',
    );
    _mgrComment = TextEditingController(text: a.managerComment);
  }

  @override
  void dispose() {
    _mgrScore.dispose();
    _mgrPercent.dispose();
    _mgrComment.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (!widget.canEdit || _saving) return;
    setState(() => _saving = true);
    final updated = widget.attribute.copyWith(
      managerScore: int.tryParse(_mgrScore.text.trim()),
      managerScorePercent: double.tryParse(_mgrPercent.text.trim()),
      managerComment: _mgrComment.text.trim(),
    );
    await widget.onSave(updated);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final a = widget.attribute;
    final editable = widget.canEdit;
    final dialogBg =
        isDark ? scheme.surfaceContainerHigh : AppColors.backgroundDeep;
    final fieldBg = AppColors.onSurface;

    return Dialog(
      backgroundColor: dialogBg,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        child: Material(
          color: dialogBg,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                child: Row(
                  children: [
                    if (editable) ...[
                      TextButton(
                        onPressed:
                            _saving ? null : () => Navigator.of(context).pop(),
                        child: Text(l10n.discard),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: _saving ? null : _confirm,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(l10n.confirm),
                      ),
                    ] else ...[
                      Expanded(
                        child: Text(
                          l10n.details,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              a.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${a.weight ?? '—'}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _RoField(
                      label: l10n.descriptionLabel,
                      value: a.description,
                      fillColor: fieldBg,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 10),
                    _RoField(
                      label: l10n.weight,
                      value: '${a.weight ?? ''}',
                      fillColor: fieldBg,
                    ),
                    const SizedBox(height: 10),
                    _RoField(
                      label: l10n.minLabel,
                      value: '${a.minAcceptedScore ?? ''}',
                      fillColor: fieldBg,
                    ),
                    const SizedBox(height: 10),
                    _RoField(
                      label: l10n.employeeScore,
                      value: '${a.employeeScore ?? ''}',
                      fillColor: fieldBg,
                    ),
                    const SizedBox(height: 10),
                    _RoField(
                      label: l10n.employeeScorePercent,
                      value: a.employeeScorePercent?.toStringAsFixed(3) ?? '',
                      fillColor: fieldBg,
                    ),
                    const SizedBox(height: 10),
                    _RoField(
                      label: l10n.employeeComment,
                      value: a.employeeComment,
                      fillColor: fieldBg,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 10),
                    if (editable) ...[
                      _EditField(
                        label: l10n.managerScore,
                        controller: _mgrScore,
                        fillColor: fieldBg,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      const SizedBox(height: 10),
                      _EditField(
                        label: l10n.managerScorePercent,
                        controller: _mgrPercent,
                        fillColor: fieldBg,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _EditField(
                        label: l10n.managerComment,
                        controller: _mgrComment,
                        fillColor: fieldBg,
                        maxLines: 3,
                      ),
                    ] else ...[
                      _RoField(
                        label: l10n.managerScore,
                        value: '${a.managerScore ?? ''}',
                        fillColor: fieldBg,
                      ),
                      const SizedBox(height: 10),
                      _RoField(
                        label: l10n.managerScorePercent,
                        value: a.managerScorePercent?.toStringAsFixed(3) ?? '',
                        fillColor: fieldBg,
                      ),
                      const SizedBox(height: 10),
                      _RoField(
                        label: l10n.managerComment,
                        value: a.managerComment,
                        fillColor: fieldBg,
                        maxLines: 3,
                      ),
                    ],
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

class _RoField extends StatelessWidget {
  const _RoField({
    required this.label,
    required this.value,
    required this.fillColor,
    this.maxLines = 1,
  });

  final String label;
  final String value;
  final Color fillColor;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: fillColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
      ),
      child: Text(
        value.trim().isEmpty ? '—' : value,
        maxLines: maxLines,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  const _EditField({
    required this.label,
    required this.controller,
    required this.fillColor,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final Color fillColor;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: fillColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.7),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

extension ManagerKpiAttributeDialogX on BuildContext {
  Future<void> openManagerAttributeDialog({
    required ManagerKpiAttribute attribute,
    required bool canEdit,
  }) {
    final cubit = read<ManagerKpiDetailCubit>();
    return showManagerKpiAttributeDialog(
      context: this,
      attribute: attribute,
      canEdit: canEdit,
      onSave: cubit.saveAttribute,
    );
  }
}
