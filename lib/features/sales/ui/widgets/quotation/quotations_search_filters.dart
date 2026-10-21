class QuotationsSearchFilters {
  const QuotationsSearchFilters({
    this.associatedBy,
    this.status,
    this.query = '',
  });

  final String? associatedBy;
  final String? status;
  final String query;

  static const empty = QuotationsSearchFilters();
}
