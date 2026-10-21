class DeliveriesSearchFilters {
  const DeliveriesSearchFilters({
    this.status,
    this.query = '',
  });

  final String? status;
  final String query;

  static const empty = DeliveriesSearchFilters();
}

const deliveryFilterStatuses = [
  'cancelled',
  'confirmed',
  'delivered',
  'draft',
  'pending',
];
