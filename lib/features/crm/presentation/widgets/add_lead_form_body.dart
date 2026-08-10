import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/add_lead_form_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddLeadFormBody extends StatelessWidget {
  const AddLeadFormBody({
    super.key,
    required this.formKey,
    required this.nameCtrl,
    required this.companyCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.valueCtrl,
    required this.notesCtrl,
    required this.stage,
    required this.owner,
    required this.source,
    required this.sources,
    required this.salesOptions,
    required this.statusLabel,
    required this.onStageChanged,
    required this.onOwnerChanged,
    required this.onSourceChanged,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController companyCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController valueCtrl;
  final TextEditingController notesCtrl;
  final LeadStage stage;
  final String? owner;
  final String source;
  final List<String> sources;
  final List<String> salesOptions;
  final String Function(LeadStage stage) statusLabel;
  final ValueChanged<LeadStage> onStageChanged;
  final ValueChanged<String?> onOwnerChanged;
  final ValueChanged<String> onSourceChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            l10n.crmNewLeadBreadcrumb.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          AddLeadSectionCard(
            title: l10n.crmPrimaryDetails,
            children: [
              AddLeadLabeledField(
                label: l10n.crmLeadName,
                child: AddLeadIconTextField(
                  controller: nameCtrl,
                  icon: Icons.person_outline_rounded,
                  hint: l10n.crmLeadNameHint,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.crmFieldRequired
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.crmCompanyName,
                child: AddLeadIconTextField(
                  controller: companyCtrl,
                  icon: Icons.business_outlined,
                  hint: l10n.crmCompanyNameHint,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.crmFieldRequired
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AddLeadSectionCard(
            title: l10n.crmContactChannels,
            children: [
              AddLeadLabeledField(
                label: l10n.crmEmailAddress,
                child: AddLeadIconTextField(
                  controller: emailCtrl,
                  icon: Icons.mail_outline_rounded,
                  hint: l10n.crmEmailHint,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return l10n.crmFieldRequired;
                    if (!value.contains('@')) return l10n.crmInvalidEmail;
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.crmPhoneNumber,
                child: AddLeadIconTextField(
                  controller: phoneCtrl,
                  icon: Icons.call_outlined,
                  hint: l10n.crmPhoneHint,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AddLeadSectionCard(
            title: l10n.crmSalesData,
            children: [
              AddLeadLabeledField(
                label: l10n.crmLeadStatus,
                child: AddLeadDropdownField<LeadStage>(
                  value: stage,
                  icon: Icons.expand_more_rounded,
                  items: {
                    LeadStage.lead,
                    LeadStage.firstAct,
                    LeadStage.secondAct,
                    LeadStage.quotation,
                    if (!const {
                      LeadStage.lead,
                      LeadStage.firstAct,
                      LeadStage.secondAct,
                      LeadStage.quotation,
                    }.contains(stage))
                      stage,
                  }.toList(growable: false),
                  labelOf: statusLabel,
                  onChanged: (v) {
                    if (v != null) onStageChanged(v);
                  },
                ),
              ),
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.crmEstimatedValue,
                child: AddLeadIconTextField(
                  controller: valueCtrl,
                  prefixText: 'EGP',
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.crmAssignedSalesperson,
                child: AddLeadDropdownField<String>(
                  value: owner,
                  hint: l10n.crmSelectSalesPerson,
                  icon: Icons.person_outline_rounded,
                  items: salesOptions,
                  labelOf: (v) => v,
                  onChanged: onOwnerChanged,
                ),
              ),
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.crmSource,
                child: AddLeadDropdownField<String>(
                  value: source,
                  icon: Icons.filter_alt_outlined,
                  items: sources,
                  labelOf: (v) => v,
                  onChanged: (v) {
                    if (v != null) onSourceChanged(v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AddLeadSectionCard(
            title: l10n.crmAdditionalNotes,
            children: [
              TextFormField(
                controller: notesCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: l10n.crmNotesHint,
                  filled: true,
                  fillColor: scheme.surface,
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.secondary,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 88),
        ],
      ),
    );
  }
}
