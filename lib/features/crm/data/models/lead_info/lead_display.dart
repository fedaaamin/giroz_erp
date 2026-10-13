/// Shared display labels for [LeadCard] and [LeadDetailsItem].
String leadDisplayCustomerName({
  required String customerName,
  required String title,
  String companyName = '',
}) {
  if (customerName.trim().isNotEmpty) return customerName.trim();
  if (title.trim().isNotEmpty) return title.trim();
  return companyName.trim();
}

/// Campaign first; optional channel names for details; then from-source / text.
String leadSourceLabel({
  required String campaignName,
  required String fromSourceName,
  required String fromText,
  String campaignChannelName = '',
  String channelName = '',
  bool includeChannelFallbacks = false,
}) {
  if (campaignName.trim().isNotEmpty) return campaignName.trim();
  if (includeChannelFallbacks) {
    if (campaignChannelName.trim().isNotEmpty) {
      return campaignChannelName.trim();
    }
    if (channelName.trim().isNotEmpty) return channelName.trim();
  }
  if (fromSourceName.trim().isNotEmpty) return fromSourceName.trim();
  return fromText.trim();
}

/// Initials from a full name (owner avatar).
String leadOwnerInitials(String assignedUserName) {
  final parts = assignedUserName.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

/// First letter of a display name (customer chip).
String leadFirstInitial(String displayName) {
  if (displayName.isEmpty) return '?';
  return displayName[0].toUpperCase();
}
