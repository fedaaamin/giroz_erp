import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/stage_slot.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class StageSlotDraft {
  const StageSlotDraft({
    required this.titleEn,
    required this.titleAr,
    required this.hours,
    this.number,
  });

  final String titleEn;
  final String titleAr;
  final int hours;
  final int? number;
}

class StageSlotEditorSheet extends StatefulWidget {
  const StageSlotEditorSheet({super.key, this.initial});

  final StageSlot? initial;

  @override
  State<StageSlotEditorSheet> createState() => _StageSlotEditorSheetState();
}

class _StageSlotEditorSheetState extends State<StageSlotEditorSheet> {
  late final TextEditingController _titleEn;
  late final TextEditingController _titleAr;
  late final TextEditingController _hours;
  late final TextEditingController _number;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _titleEn = TextEditingController(text: i?.titleEn ?? '');
    _titleAr = TextEditingController(text: i?.titleAr ?? '');
    _hours = TextEditingController(text: '${i?.hours ?? 24}');
    _number = TextEditingController(text: i == null ? '' : '${i.number}');
  }

  @override
  void dispose() {
    _titleEn.dispose();
    _titleAr.dispose();
    _hours.dispose();
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final editing = widget.initial != null;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  editing ? l10n.crmEditStage : l10n.crmAddStage,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _titleEn,
                  decoration: InputDecoration(
                    labelText: l10n.crmStageTitleEn,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleAr,
                  decoration: InputDecoration(
                    labelText: l10n.crmStageTitleAr,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _hours,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.crmStageHoursLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          if (n == null || n <= 0) return l10n.requiredField;
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _number,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.crmStageNumberLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      Navigator.pop(
                        context,
                        StageSlotDraft(
                          titleEn: _titleEn.text.trim(),
                          titleAr: _titleAr.text.trim(),
                          hours: int.parse(_hours.text.trim()),
                          number: int.tryParse(_number.text.trim()),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(editing ? l10n.saveChanges : l10n.crmAddStage),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
