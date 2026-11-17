/// Wrap a value for copyWith: omit = keep, `Optional(null)` = clear.
class Optional<T> {
  const Optional(this.value);

  final T? value;
}
