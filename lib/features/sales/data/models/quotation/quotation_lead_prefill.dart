import 'package:equatable/equatable.dart';

/// CRM lead context used to pre-fill the add-quotation form.
class QuotationLeadPrefill extends Equatable {
  const QuotationLeadPrefill({
    required this.leadId,
    required this.customerId,
    required this.customerName,
    required this.leadName,
    this.assignedUserId = '',
    this.associatedBy,
    this.estimatedAmount,
  });

  final String leadId;
  final String customerId;
  final String customerName;
  final String leadName;
  final String assignedUserId;
  final String? associatedBy;
  final double? estimatedAmount;

  @override
  List<Object?> get props => [
        leadId,
        customerId,
        customerName,
        leadName,
        assignedUserId,
        associatedBy,
        estimatedAmount,
      ];
}
