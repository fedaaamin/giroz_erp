import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/deleted/deleted_lead_card.dart';


import 'empty_deleted_page.dart';

class CrmDeletedLeadsList extends StatelessWidget {
  const CrmDeletedLeadsList({
    super.key,
    required this.items,
    required this.scheme,
    required this.loading,
  });

  final List<DeletedLead> items;
  final ColorScheme scheme;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading && items.isEmpty) {
      return ListView(physics: const AlwaysScrollableScrollPhysics());
    }
    if (items.isEmpty) return emptyDeletedPage(context, scheme);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => DeletedLeadCard(lead: items[index]),
    );
  }


}
