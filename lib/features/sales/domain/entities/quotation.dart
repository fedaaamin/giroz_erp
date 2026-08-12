import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';

class Quotation extends Equatable {
  const Quotation({
    required this.id,
    required this.number,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.expiryDate,
    this.currency = 'EGP',
    this.notes,
    this.associatedBy,
    this.leadName,
    this.paymentTerm,
    this.lineItems = const [],
  });

  final String id;
  final String number;
  final String customerName;
  final double amount;
  final String status;
  final DateTime createdAt;
  final DateTime? expiryDate;
  final String currency;
  final String? notes;
  final String? associatedBy;
  final String? leadName;
  final String? paymentTerm;
  final List<SalesOrderLineItem> lineItems;

  double get itemsTotal =>
      lineItems.fold<double>(0, (sum, item) => sum + item.total);

  Quotation copyWith({
    String? id,
    String? number,
    String? customerName,
    double? amount,
    String? status,
    DateTime? createdAt,
    DateTime? expiryDate,
    String? currency,
    String? notes,
    String? associatedBy,
    String? leadName,
    String? paymentTerm,
    List<SalesOrderLineItem>? lineItems,
    bool clearExpiryDate = false,
    bool clearNotes = false,
    bool clearAssociatedBy = false,
    bool clearLeadName = false,
    bool clearPaymentTerm = false,
  }) {
    return Quotation(
      id: id ?? this.id,
      number: number ?? this.number,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      currency: currency ?? this.currency,
      notes: clearNotes ? null : (notes ?? this.notes),
      associatedBy:
          clearAssociatedBy ? null : (associatedBy ?? this.associatedBy),
      leadName: clearLeadName ? null : (leadName ?? this.leadName),
      paymentTerm: clearPaymentTerm ? null : (paymentTerm ?? this.paymentTerm),
      lineItems: lineItems ?? this.lineItems,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        customerName,
        amount,
        status,
        createdAt,
        expiryDate,
        currency,
        notes,
        associatedBy,
        leadName,
        paymentTerm,
        lineItems,
      ];
}
