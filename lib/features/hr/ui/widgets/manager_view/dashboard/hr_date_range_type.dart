bool isCustomDateRangeType({String? id, String? name}) {
  final rawId = id?.trim().toLowerCase() ?? '';
  if (rawId == 'custom') return true;
  final rawName = name?.trim().toLowerCase() ?? '';
  return rawName == 'custom';
}
