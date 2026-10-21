class ReturnsSearchFilters {
  const ReturnsSearchFilters({
    this.status,
    this.query = '',
  });

  final String? status;
  final String query;

  static const empty = ReturnsSearchFilters();
}

const returnFilterStatuses = [
  'cancelled',
  'confirmed',
  'delivered',
  'draft',
  'pending',
  'received',
];
