/// One row in a [ManagerOptionPickerSheet].
class ManagerPickerOption<T> {
  const ManagerPickerOption({
    required this.value,
    required this.title,
    this.subtitle = '',
    this.badge = '',
    this.selected = false,
  });

  final T value;
  final String title;
  final String subtitle;

  /// Short red tag after the title (for example "top outstanding").
  final String badge;
  final bool selected;
}
