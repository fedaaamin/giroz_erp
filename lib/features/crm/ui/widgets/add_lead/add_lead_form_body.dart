import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filter/lead_source_lookup.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_section_card.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_rating_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import 'add_lead_fieldText.dart';
import 'add_lead_icon_textField.dart';
import 'dropDown_field.dart';

class AddLeadFormBody extends StatelessWidget {
  const AddLeadFormBody({
    super.key,
    required this.formKey,
    required this.nameCtrl,
    required this.customerId,
    required this.customers,
    required this.valueCtrl,
    required this.fromOtherCtrl,
    required this.ownerId,
    required this.sourceId,
    required this.leadSources,
    required this.campaignId,
    required this.campaignChannelId,
    required this.outsideChannelId,
    required this.campaigns,
    required this.outsideChannels,
    required this.salesOptions,
    required this.rating,
    required this.onCustomerChanged,
    required this.onCreateCustomer,
    required this.onOwnerChanged,
    required this.onSourceChanged,
    required this.onCampaignChanged,
    required this.onCampaignChannelChanged,
    required this.onOutsideChannelChanged,
    required this.onRatingChanged,
    this.showErrors = false,
    this.canChangeOwner = true,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final String? customerId;
  final List<CrmLookupModel> customers;
  final TextEditingController valueCtrl;
  final TextEditingController fromOtherCtrl;
  final String? ownerId;
  final String sourceId;
  final List<CrmLookupModel> leadSources;
  final String? campaignId;
  final String? campaignChannelId;
  final String? outsideChannelId;
  final List<CrmCampaignLookup> campaigns;
  final List<CrmLookupModel> outsideChannels;
  final List<CrmLookupModel> salesOptions;
  final int rating;
  final ValueChanged<String?> onCustomerChanged;
  final VoidCallback onCreateCustomer;
  final ValueChanged<String?> onOwnerChanged;
  final ValueChanged<String> onSourceChanged;
  final ValueChanged<String?> onCampaignChanged;
  final ValueChanged<String?> onCampaignChannelChanged;
  final ValueChanged<String?> onOutsideChannelChanged;
  final ValueChanged<int> onRatingChanged;
  final bool showErrors;
  final bool canChangeOwner;

  String? _requiredError(bool empty, String message) =>
      showErrors && empty ? message : null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final requiredText = l10n.crmFieldRequired;
    final claims = context.watch<ClaimsCubit>().state;
    final canListCustomers = SalesClaimAccess.canListCustomers(claims);
    final canCreateCustomer = SalesClaimAccess.canCreateCustomer(claims);
    String sourceLabel(String id) {
      for (final item in leadSources) {
        if (item.id == id) return item.name;
      }
      if (LeadSourceLookup.isCampaign(id)) return l10n.crmSourceCampaign;
      if (LeadSourceLookup.isOutside(id)) return l10n.crmSourceOutside;
      if (LeadSourceLookup.isOther(id)) return l10n.crmSourceOther;
      return id;
    }

    final selectedCampaign = campaigns.where((e) => e.id == campaignId);
    final channels = selectedCampaign.isEmpty
        ? const <CrmLookupModel>[]
        : selectedCampaign.first.channels;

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
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? requiredText : null,
                ),
              ),
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.customerName,
                child: AddLeadDropdownField<String>(
                  value: customerId,
                  hint: l10n.selectCustomer,
                  icon: Icons.business_outlined,
                  enabled: canListCustomers,
                  errorText: _requiredError(
                    (customerId ?? '').isEmpty,
                    requiredText,
                  ),
                  items: [
                    if (canListCustomers)
                      for (final item in customers) item.id,
                  ],
                  labelOf: (id) {
                    for (final item in customers) {
                      if (item.id == id) return item.name;
                    }
                    return id;
                  },
                  createLabel: l10n.createNewCustomer,
                  onCreate: canCreateCustomer ? onCreateCustomer : null,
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
                  errorText: _requiredError(
                    valueCtrl.text.trim().isEmpty,
                    requiredText,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? requiredText : null,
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
                  errorText: _requiredError(
                    canChangeOwner && (ownerId ?? '').isEmpty,
                    requiredText,
                  ),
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
                child: AddLeadDropdownField<String>(
                  value: sourceId,
                  icon: Icons.filter_alt_outlined,
                  items: [for (final item in leadSources) item.id],
                  labelOf: sourceLabel,
                  onChanged: (v) {
                    if (v != null) onSourceChanged(v);
                  },
                ),
              ),
              if (LeadSourceLookup.isCampaign(sourceId)) ...[
                const SizedBox(height: 12),
                AddLeadLabeledField(
                  label: l10n.crmSourceCampaign,
                  child: AddLeadDropdownField<String>(
                    value: campaignId,
                    hint: l10n.pleaseSelect,
                    icon: Icons.campaign_outlined,
                    errorText: _requiredError(
                      (campaignId ?? '').isEmpty,
                      requiredText,
                    ),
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
                    errorText: _requiredError(
                      (campaignChannelId ?? '').isEmpty,
                      requiredText,
                    ),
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
              if (LeadSourceLookup.isOutside(sourceId)) ...[
                const SizedBox(height: 12),
                AddLeadLabeledField(
                  label: l10n.crmSelectChannel,
                  child: AddLeadDropdownField<String>(
                    value: outsideChannelId,
                    hint: l10n.pleaseSelect,
                    icon: Icons.hub_outlined,
                    errorText: _requiredError(
                      (outsideChannelId ?? '').isEmpty,
                      requiredText,
                    ),
                    items: [for (final item in outsideChannels) item.id],
                    labelOf: (id) {
                      for (final item in outsideChannels) {
                        if (item.id == id) return item.name;
                      }
                      return id;
                    },
                    onChanged: onOutsideChannelChanged,
                  ),
                ),
              ],
              if (LeadSourceLookup.isOther(sourceId)) ...[
                const SizedBox(height: 12),
                AddLeadLabeledField(
                  label: l10n.crmSourceOther,
                  child: AddLeadIconTextField(
                    controller: fromOtherCtrl,
                    icon: Icons.edit_note_rounded,
                    hint: l10n.crmNotesHint,
                    textInputAction: TextInputAction.done,
                    errorText: _requiredError(
                      fromOtherCtrl.text.trim().isEmpty,
                      requiredText,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? requiredText : null,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              AddLeadLabeledField(
                label: l10n.crmFeedbackRating,
                child: AddLeadRatingField(
                  rating: rating,
                  onChanged: onRatingChanged,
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
