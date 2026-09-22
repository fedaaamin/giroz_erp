import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_attribute_dialog_fields.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_attribute_dialog_header.dart';

Future<void> showManagerKpiAttributeDialog({
  required BuildContext context,
  required ManagerKpiAttribute attribute,
  required bool canEdit,
  required Future<void> Function(ManagerKpiAttribute updated) onSave,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => ManagerKpiAttributeDialog(
      attribute: attribute,
      canEdit: canEdit,
      onSave: onSave,
    ),
  );
}

class ManagerKpiAttributeDialog extends StatefulWidget {
  const ManagerKpiAttributeDialog({
    super.key,
    required this.attribute,
    required this.canEdit,
    required this.onSave,
  });

  final ManagerKpiAttribute attribute;
  final bool canEdit;
  final Future<void> Function(ManagerKpiAttribute updated) onSave;

  @override
  State<ManagerKpiAttributeDialog> createState() =>
      _ManagerKpiAttributeDialogState();
}

class _ManagerKpiAttributeDialogState extends State<ManagerKpiAttributeDialog> {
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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg =
        isDark ? scheme.surfaceContainerHigh : AppColors.backgroundDeep;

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
              ManagerKpiAttributeDialogHeader(
                editable: widget.canEdit,
                saving: _saving,
                onDiscard: () => Navigator.of(context).pop(),
                onConfirm: _confirm,
              ),
              Expanded(
                child: ManagerKpiAttributeDialogFields(
                  attribute: widget.attribute,
                  editable: widget.canEdit,
                  mgrScore: _mgrScore,
                  mgrPercent: _mgrPercent,
                  mgrComment: _mgrComment,
                  fillColor: AppColors.onSurface,
                ),
              ),
            ],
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
