import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_models.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmTicketEditorSheet extends StatefulWidget {
  const CrmTicketEditorSheet({super.key, this.initial});

  final CrmTicket? initial;

  @override
  State<CrmTicketEditorSheet> createState() => _CrmTicketEditorSheetState();
}

class _CrmTicketEditorSheetState extends State<CrmTicketEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _customer;
  late String _status;
  late IconData _icon;
  late bool _errorAccent;
  final _formKey = GlobalKey<FormState>();

  static const _statuses = ['Open', 'In Progress', 'Closed'];
  static const _icons = <IconData>[
    Icons.confirmation_number_outlined,
    Icons.event_available_outlined,
    Icons.description_outlined,
    Icons.support_agent_rounded,
    Icons.priority_high_rounded,
  ];

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _title = TextEditingController(text: i?.title ?? '');
    _description = TextEditingController(text: i?.description ?? '');
    _customer = TextEditingController(text: i?.customer ?? '');
    _status = i?.status ?? 'Open';
    _icon = i?.icon ?? Icons.confirmation_number_outlined;
    _errorAccent = i?.isErrorAccent ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _customer.dispose();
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
                  editing ? l10n.crmEditTicket : l10n.crmAddTicket,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _title,
                  decoration: InputDecoration(
                    labelText: l10n.crmTicketTitleHint,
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
                    labelText: l10n.crmTicketDescription,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customer,
                  decoration: InputDecoration(
                    labelText: l10n.crmCustomer,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(
                    labelText: l10n.crmTicketStatus,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    for (final s in _statuses)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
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
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.crmReasonErrorAccent),
                  value: _errorAccent,
                  activeThumbColor: AppColors.secondary,
                  onChanged: (v) => setState(() => _errorAccent = v),
                ),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      Navigator.pop(
                        context,
                        CrmTicketDraft(
                          title: _title.text.trim(),
                          description: _description.text.trim(),
                          status: _status,
                          customer: _customer.text.trim().isEmpty
                              ? '—'
                              : _customer.text.trim(),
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
                    child: Text(editing ? l10n.saveChanges : l10n.crmAddTicket),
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
