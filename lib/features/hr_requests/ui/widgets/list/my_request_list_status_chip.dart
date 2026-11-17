import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/request_status_chip.dart';

class MyRequestListStatusChip extends StatelessWidget {
  const MyRequestListStatusChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return RequestStatusChip(label: label);
  }
}
