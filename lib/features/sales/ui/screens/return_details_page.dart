import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/screens/return_details_page_state.dart';

class ReturnDetailsPage extends StatefulWidget {
  const ReturnDetailsPage({
    super.key,
    required this.returnId,
    this.onHome,
  });

  final String returnId;
  final VoidCallback? onHome;

  @override
  State<ReturnDetailsPage> createState() => ReturnDetailsPageState();
}
