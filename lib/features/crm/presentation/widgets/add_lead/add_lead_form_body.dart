import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/add_lead/add_lead_form_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddLeadFormBody extends StatelessWidget {
  const AddLeadFormBody({
    super.key,
    required this.formKey,
    required this.nameCtrl,
    required this.customer,
    required this.customers,
    required this.valueCtrl,
    required this.notesCtrl,
    required this.owner,
    required this.sourceFilter,
    required this.campaignName,
    required this.campaignChannel,
    required this.outsideChannel,
    required this.campaignNames,
    required this.salesOptions,
    required this.onCustomerChanged,
    required this.onOwnerChanged,
    required this.onSourceChanged,
    required this.onCampaignNameChanged,
    required this.onCampaignChannelChanged,
    required this.onOutsideChannelChanged,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final String? customer;
  final List<String> customers;
  final TextEditingController valueCtrl;
  final TextEditingController notesCtrl;
  final String? owner;
  final LeadSourceFilter sourceFilter;
  final String? campaignName;
  final LeadSourceChannel? campaignChannel;
  final LeadSourceChannel? outsideChannel;
  final List<String> campaignNames;
  final List<String> salesOptions;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<String?> onOwnerChanged;
  final ValueChanged<LeadSourceFilter> onSourceChanged;
  final ValueChanged<String?> onCampaignNameChanged;
  final ValueChanged<LeadSourceChannel?> onCampaignChannelChanged;
  final ValueChanged<LeadSourceChannel?> onOutsideChannelChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    String sourceLabel(LeadSourceFilter filter) => switch (filter) {
          LeadSourceFilter.campaign => l10n.crmSourceCampaign,
          LeadSourceFilter.outside => l10n.crmSourceOutside,
          LeadSourceFilter.other => l10n.crmSourceOther,
        };
    String channelLabel(LeadSourceChannel channel) => switch (channel) {
          LeadSourceChannel.insta => l10n.crmChannelInsta,
          LeadSourceChannel.calls => l10n.crmChannelCalls,
          LeadSourceChannel.linkedin => l10n.crmChannelLinkedIn,
        };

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
                  value: customer,
                  hint: l10n.selectCustomer,
                  icon: Icons.business_outlined,
                  items: customers,
                  labelOf: (v) => v,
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
                    value: campaignName,
                    hint: l10n.pleaseSelect,
                    icon: Icons.campaign_outlined,
                    items: campaignNames,
                    labelOf: (v) => v,
                    onChanged: onCampaignNameChanged,
                  ),
                ),
                const SizedBox(height: 12),
                AddLeadLabeledField(
                  label: l10n.crmCampaignChannel,
                  child: AddLeadDropdownField<LeadSourceChannel>(
                    value: campaignChannel,
                    hint: l10n.pleaseSelect,
                    icon: Icons.hub_outlined,
                    items: LeadSourceChannel.values,
                    labelOf: channelLabel,
                    onChanged: onCampaignChannelChanged,
                  ),
                ),
              ],
              if (sourceFilter == LeadSourceFilter.outside) ...[
                const SizedBox(height: 12),
                AddLeadLabeledField(
                  label: l10n.crmChannelsOutCampaign,
                  child: AddLeadDropdownField<LeadSourceChannel>(
                    value: outsideChannel,
                    hint: l10n.pleaseSelect,
                    icon: Icons.call_split_outlined,
                    items: LeadSourceChannel.values,
                    labelOf: channelLabel,
                    onChanged: onOutsideChannelChanged,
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
