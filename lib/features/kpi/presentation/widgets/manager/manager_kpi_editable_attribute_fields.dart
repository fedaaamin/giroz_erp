import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_edit_field.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_readonly_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiEditableAttributeFields extends StatefulWidget {
  const ManagerKpiEditableAttributeFields({
    super.key,
    required this.attribute,
  });

  final ManagerKpiAttribute attribute;

  @override
  State<ManagerKpiEditableAttributeFields> createState() =>
      _ManagerKpiEditableAttributeFieldsState();
}

class _ManagerKpiEditableAttributeFieldsState
    extends State<ManagerKpiEditableAttributeFields> {
  late final TextEditingController _mgrScore;
  late final TextEditingController _mgrPercent;
  late final TextEditingController _mgrComment;

  @override
  void initState() {
    super.initState();
    final a = widget.attribute;
    _mgrScore = TextEditingController(text: a.managerScore?.toString() ?? '');
    _mgrPercent = TextEditingController(
      text: a.managerScorePercent?.toStringAsFixed(
            (a.managerScorePercent ?? 0) % 1 == 0 ? 0 : 3,
          ) ??
          '0',
    );
    _mgrComment = TextEditingController(text: a.managerComment);
  }

  @override
  void didUpdateWidget(covariant ManagerKpiEditableAttributeFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attribute.id != widget.attribute.id) {
      final a = widget.attribute;
      _mgrScore.text = a.managerScore?.toString() ?? '';
      _mgrPercent.text = a.managerScorePercent?.toStringAsFixed(
            (a.managerScorePercent ?? 0) % 1 == 0 ? 0 : 3,
          ) ??
          '0';
      _mgrComment.text = a.managerComment;
    }
  }

  @override
  void dispose() {
    _mgrScore.dispose();
    _mgrPercent.dispose();
    _mgrComment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final updated = widget.attribute.copyWith(
      managerScore: int.tryParse(_mgrScore.text.trim()),
      managerScorePercent: double.tryParse(_mgrPercent.text.trim()),
      managerComment: _mgrComment.text.trim(),
    );
    await context.read<ManagerKpiDetailCubit>().saveAttribute(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = widget.attribute;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManagerKpiReadonlyField(
          label: l10n.descriptionLabel,
          value: a.description,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(label: l10n.weight, value: '${a.weight ?? ''}'),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.minLabel,
          value: '${a.minAcceptedScore ?? ''}',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeScore,
          value: '${a.employeeScore ?? ''}',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeScorePercent,
          value: a.employeeScorePercent?.toStringAsFixed(3) ?? '',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeComment,
          value: a.employeeComment,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ManagerKpiEditField(
          label: l10n.managerScore,
          controller: _mgrScore,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 10),
        ManagerKpiEditField(
          label: l10n.managerScorePercent,
          controller: _mgrPercent,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 10),
        ManagerKpiEditField(
          label: l10n.managerComment,
          controller: _mgrComment,
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(backgroundColor: AppColors.secondary),
            child: Text(l10n.confirm),
          ),
        ),
      ],
    );
  }
}
