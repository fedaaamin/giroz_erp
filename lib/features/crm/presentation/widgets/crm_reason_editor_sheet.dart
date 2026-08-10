import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/deletion_reason.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmReasonDraft {
  const CrmReasonDraft({
    required this.title,
    required this.description,
    required this.icon,
    required this.isErrorAccent,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool isErrorAccent;
}

class CrmReasonEditorSheet extends StatefulWidget {
  const CrmReasonEditorSheet({super.key, this.initial});

  final DeletionReason? initial;

  @override
  State<CrmReasonEditorSheet> createState() => _CrmReasonEditorSheetState();
}

class _CrmReasonEditorSheetState extends State<CrmReasonEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late IconData _icon;
  late bool _errorAccent;
  final _formKey = GlobalKey<FormState>();

  static const _icons = <IconData>[
    Icons.content_copy_rounded,
    Icons.error_outline_rounded,
    Icons.sentiment_dissatisfied_rounded,
    Icons.sell_outlined,
    Icons.analytics_outlined,
    Icons.rule_rounded,
    Icons.block_rounded,
    Icons.schedule_rounded,
  ];

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.title ?? '');
    _description = TextEditingController(text: initial?.description ?? '');
    _icon = initial?.icon ?? Icons.content_copy_rounded;
    _errorAccent = initial?.isErrorAccent ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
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
                  editing ? l10n.crmEditReason : l10n.crmAddReason,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.crmReasonTitle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.crmReasonDescription,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.crmReasonIcon,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final icon in _icons)
                      ChoiceChip(
                        selected: _icon == icon,
                        label: Icon(icon, size: 18),
                        onSelected: (_) => setState(() => _icon = icon),
                        selectedColor:
                            AppColors.secondary.withValues(alpha: 0.15),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.crmReasonErrorAccent),
                  value: _errorAccent,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (v) => setState(() => _errorAccent = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      Navigator.of(context).pop(
                        CrmReasonDraft(
                          title: _title.text.trim(),
                          description: _description.text.trim(),
                          icon: _icon,
                          isErrorAccent: _errorAccent,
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
                    child: Text(editing ? l10n.saveChanges : l10n.crmAddReason),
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
