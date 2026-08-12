import 'package:equatable/equatable.dart';

/// CRM lead context used to pre-fill the add-quotation form.
class QuotationLeadPrefill extends Equatable {
  const QuotationLeadPrefill({
    required this.leadId,
    required this.customerName,
    required this.leadName,
    this.estimatedAmount,
    this.associatedBy,
  });

  final String leadId;
  final String customerName;
  final String leadName;
  final double? estimatedAmount;
  final String? associatedBy;

  @override
  List<Object?> get props =>
      [leadId, customerName, leadName, estimatedAmount, associatedBy];
}
