/// Returns [id] only when it exists in [existingIds]; otherwise null.
TId? safeSelectedId<TId>({
  required Iterable<TId> existingIds,
  required TId? id,
}) {
  if (id == null) return null;
  for (final existingId in existingIds) {
    if (existingId == id) return id;
  }
  return null;
}
