/// Predefined reasons when deleting a lead before quotation stage.
enum LeadDeletionReason {
  highPrice,
  competitor,
  noResponse,
  invalidLead;

  String defaultLabel() => switch (this) {
        LeadDeletionReason.highPrice => 'High Price',
        LeadDeletionReason.competitor => 'Competitor',
        LeadDeletionReason.noResponse => 'No Response',
        LeadDeletionReason.invalidLead => 'Invalid Lead',
      };

  static const defaults = LeadDeletionReason.values;
}
