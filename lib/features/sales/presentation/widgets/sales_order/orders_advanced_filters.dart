class OrdersAdvancedFilters {
  const OrdersAdvancedFilters({
    this.salesRep,
    this.status,
    this.query = '',
  });

  final String? salesRep;
  final String? status;
  final String query;

  static const empty = OrdersAdvancedFilters();
}
