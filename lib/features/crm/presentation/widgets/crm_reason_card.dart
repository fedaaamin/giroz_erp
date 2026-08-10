import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/deletion_reason.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_catalog_card.dart';

class CrmReasonCard extends StatelessWidget {
  const CrmReasonCard({
    super.key,
    required this.reason,
    required this.onMore,
    required this.onTap,
  });

  final DeletionReason reason;
  final VoidCallback onMore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CrmCatalogCard(
      title: reason.title,
      description: reason.description,
      icon: reason.icon,
      isErrorAccent: reason.isErrorAccent,
      onMore: onMore,
      onTap: onTap,
    );
  }
}
