import 'package:equatable/equatable.dart';

class SalesDashboardFilters extends Equatable {
  const SalesDashboardFilters({
    this.datePresetKey,
    this.datePresetLabel,
    this.userId,
    this.userName,
    this.customerId,
    this.customerName,
    this.fromDate,
    this.toDate,
  });

  final String? datePresetKey;
  final String? datePresetLabel;
  final String? userId;
  final String? userName;
  final String? customerId;
  final String? customerName;
  final DateTime? fromDate;
  final DateTime? toDate;

  static const empty = SalesDashboardFilters();

  List<String> get customers {
    final name = customerName?.trim() ?? '';
    if (name.isEmpty) return const [];
    return [name];
  }

  bool get isEmpty =>
      _blank(datePresetKey) &&
      _blank(userId) &&
      _blank(customerId) &&
      fromDate == null &&
      toDate == null;

  bool get isActive => !isEmpty;

  SalesDashboardFilters copyWith({
    String? datePresetKey,
    String? datePresetLabel,
    String? userId,
    String? userName,
    String? customerId,
    String? customerName,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDatePreset = false,
    bool clearUser = false,
    bool clearCustomer = false,
    bool clearFromDate = false,
    bool clearToDate = false,
  }) {
    return SalesDashboardFilters(
      datePresetKey: clearDatePreset
          ? null
          : (datePresetKey ?? this.datePresetKey),
      datePresetLabel: clearDatePreset
          ? null
          : (datePresetLabel ?? this.datePresetLabel),
      userId: clearUser ? null : (userId ?? this.userId),
      userName: clearUser ? null : (userName ?? this.userName),
      customerId: clearCustomer ? null : (customerId ?? this.customerId),
      customerName: clearCustomer ? null : (customerName ?? this.customerName),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
    );
  }

  @override
  List<Object?> get props => [
    datePresetKey,
    datePresetLabel,
    userId,
    userName,
    customerId,
    customerName,
    fromDate,
    toDate,
  ];
}

bool _blank(String? value) => value == null || value.trim().isEmpty;
