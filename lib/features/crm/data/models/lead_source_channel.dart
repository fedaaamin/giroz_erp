enum LeadSourceChannel {
  insta,
  calls,
  linkedin;

  String get label => name;

  bool matches(String leadSource) {
    final normalized = leadSource.trim().toLowerCase();
    return switch (this) {
      LeadSourceChannel.insta =>
        normalized.contains('insta') || normalized.contains('instagram'),
      LeadSourceChannel.calls =>
        normalized.contains('call') ||
        normalized.contains('outbound') ||
        normalized.contains('phone'),
      LeadSourceChannel.linkedin => normalized.contains('linkedin'),
    };
  }
}
