enum LeadSourceFilter {
  campaign,
  outside,
  other;

  int get sourceId => index + 1;

  static const _campaignKeys = {
    'organic',
    'organic search',
    'website',
    'referral',
    'linkedin',
    'social media',
    'search',
    'events',
    'expo',
    'facebook',
    'instagram',
  };

  static const _outsideKeys = {
    'direct',
    'direct outreach',
    'outbound',
    'manual',
    'cold call',
  };

  bool matches(String leadSource) {
    final normalized = leadSource.trim().toLowerCase();
    if (normalized.isEmpty) return this == LeadSourceFilter.other;

    return switch (this) {
      LeadSourceFilter.campaign => _isCampaign(normalized),
      LeadSourceFilter.outside => _isOutside(normalized),
      LeadSourceFilter.other =>
        !_isCampaign(normalized) && !_isOutside(normalized),
    };
  }

  static bool _isCampaign(String source) {
    if (_campaignKeys.contains(source)) return true;
    return source.contains('organic') ||
        source.contains('referral') ||
        source.contains('linkedin') ||
        source.contains('website') ||
        source.contains('search') ||
        source.contains('event') ||
        source.contains('expo') ||
        source.contains('social');
  }

  static bool _isOutside(String source) {
    if (_outsideKeys.contains(source)) return true;
    return source.contains('direct') ||
        source.contains('outbound') ||
        source.contains('cold');
  }
}
