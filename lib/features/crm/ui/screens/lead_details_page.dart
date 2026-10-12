import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_write_request.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_page_state.dart';

class LeadDetailsPage extends StatefulWidget {
  const LeadDetailsPage({
    super.key,
    required this.card,
    required this.onUpdate,
    this.onLoadDetails,
    this.onAddComment,
    this.onEditComment,
    this.onDeleteComment,
    this.onDelete,
    this.onHome,
    this.salesPeople = const [],
    this.customers = const [],
    this.campaigns = const [],
    this.outsideChannels = const [],
    this.stages = const [],
  });

  final LeadCard card;
  final Future<void> Function(LeadWriteRequest request) onUpdate;
  final Future<LeadDetails> Function(LeadCard card)? onLoadDetails;
  final Future<void> Function(String historyLineId, String comment)?
  onAddComment;
  final Future<void> Function(String commentId, String commentText)?
  onEditComment;
  final Future<void> Function(String commentId)? onDeleteComment;
  final Future<bool> Function(String leadId)? onDelete;
  final VoidCallback? onHome;
  final List<CrmLookupModel> salesPeople;
  final List<CrmLookupModel> customers;
  final List<CrmCampaignLookup> campaigns;
  final List<CrmLookupModel> outsideChannels;
  final List<CrmPipelineStageLookUp> stages;

  @override
  State<LeadDetailsPage> createState() => LeadDetailsPageState();
}

