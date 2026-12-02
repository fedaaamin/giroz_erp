import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

class CollectDraft {
  String? invoiceId;
  PaymentMethod method = PaymentMethod.cash;
  final amount = TextEditingController();
}
