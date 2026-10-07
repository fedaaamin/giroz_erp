import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_form_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddLeadFormBody extends StatelessWidget {
  const AddLeadFormBody({
    super.key,
    required this.formKey,
    required this.nameCtrl,
    required this.customerId,
    required this.customers,
    required this.valueCtrl,
    required this.notesCtrl,
    required this.ownerId,
    required this.sourceFilter,
    required this.campaignId,
    required this.campaignChannelId,
    required this.campaigns,
    required this.salesOptions,
    required this.onCustomerChanged,
    required this.onOwnerChanged,
    required this.onSourceChanged,
    required this.onCampaignChanged,
    required this.onCampaignChannelChanged,
    this.canChangeOwner = true,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final String? customerId;
  final List<CrmNamedOption> customers;
  final TextEditingController valueCtrl;
  final TextEditingController notesCtrl;
  final String? ownerId;
  final LeadSourceFilter sourceFilter;
  final String? campaignId;
  final String? campaignChannelId;
  final List<CrmCampaignLookup> campaigns;
  final List<CrmNamedOption> salesOptions;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<String?> onOwnerChanged;
  final ValueChanged<LeadSourceFilter> onSourceChanged;
  final ValueChanged<String?> onCampaignChanged;
  final ValueChanged<String?> onCampaignChannelChanged;
  final bool canChangeOwner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    String sourceLabel(LeadSourceFilter filter) => switch (filter) {
          LeadSourceFilter.campaign => l10n.crmSourceCampaign,
          LeadSourceFilter.outside => l10n.crmSourceOutside,
          LeadSourceFilter.other => l10n.crmSourceOther,
        };
    final selectedCampaign = campaigns.where((e) => e.id == campaignId);
    final channels =
        selectedCampaign.isEmpty ? const <CrmNamedOption>[] : selectedCampaign.first.channels;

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
                label: l10n.customerName,
                child: AddLeadDropdownField<String>(
                  value: customerId,
                  hint: l10n.selectCustomer,
                  icon: Icons.business_outlined,
                  items: [for (final item in customers) item.id],
                  labelOf: (id) {
                    for (final item in customers) {
                      if (item.id == id) return item.name;
                    }
                    return id;
                  },
                  onChanged: onCustomerChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AddLeadSectionCard(
            title: l10n.crmSalesData,
            children: [
              AddLeadLabeledField(
                label: l10n.crmTargetedAmount,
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
                  value: ownerId,
                  hint: l10n.crmSelectSalesPerson,
                  icon: Icons.person_outline_rounded,
                  enabled: canChangeOwner,
                  items: [for (final item in salesOptions) item.id],
                  labelOf: (id) {
                    for (final item in salesOptions) {
                      if (item.id == id) return item.name;
                    }
                    return id;
                  },
                  onChanged: onOwnerChanged,
                ),
              ),
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.crmSource,
                child: AddLeadDropdownField<LeadSourceFilter>(
                  value: sourceFilter,
                  icon: Icons.filter_alt_outlined,
                  items: LeadSourceFilter.values,
                  labelOf: sourceLabel,
                  onChanged: (v) {
                    if (v != null) onSourceChanged(v);
                  },
                ),
              ),
              if (sourceFilter == LeadSourceFilter.campaign) ...[
                const SizedBox(height: 12),
                AddLeadLabeledField(
                  label: l10n.crmSourceCampaign,
                  child: AddLeadDropdownField<String>(
                    value: campaignId,
                    hint: l10n.pleaseSelect,
                    icon: Icons.campaign_outlined,
                    items: [for (final item in campaigns) item.id],
                    labelOf: (id) {
                      for (final item in campaigns) {
                        if (item.id == id) return item.title;
                      }
                      return id;
                    },
                    onChanged: onCampaignChanged,
                  ),
                ),
                const SizedBox(height: 12),
                AddLeadLabeledField(
                  label: l10n.crmCampaignChannel,
                  child: AddLeadDropdownField<String>(
                    value: campaignChannelId,
                    hint: l10n.pleaseSelect,
                    icon: Icons.hub_outlined,
                    items: [for (final item in channels) item.id],
                    labelOf: (id) {
                      for (final item in channels) {
                        if (item.id == id) return item.name;
                      }
                      return id;
                    },
                    onChanged: onCampaignChannelChanged,
                  ),
                ),
              ],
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
