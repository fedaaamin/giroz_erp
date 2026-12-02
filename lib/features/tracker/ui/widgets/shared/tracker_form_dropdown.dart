import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_form_field_deco.dart';

/// Same pattern as tasks [CreateProjectSelectField]:
/// field-sized box; options list opens under the box.
class TrackerFormDropdown<T extends Object> extends StatefulWidget {
  const TrackerFormDropdown({
    super.key,
    required this.label,
    required this.entries,
    required this.onSelected,
    this.value,
    this.leadingIcon,
    this.enabled = true,
    this.hintText,
  });

  final String label;
  final T? value;
  final List<DropdownMenuEntry<T>> entries;
  final ValueChanged<T?> onSelected;
  final Widget? leadingIcon;
  final bool enabled;
  final String? hintText;

  @override
  State<TrackerFormDropdown<T>> createState() => _TrackerFormDropdownState<T>();
}

class _TrackerFormDropdownState<T extends Object>
    extends State<TrackerFormDropdown<T>> {
  bool _open = false;

  void _toggleOpen() {
    if (!widget.enabled) return;
    setState(() => _open = !_open);
  }

  void _pick(T? value) {
    widget.onSelected(value);
    setState(() => _open = false);
  }

  InputDecoration _fieldDeco(ColorScheme scheme, bool isDark) {
    return trackerFormFieldDeco(scheme, isDark).copyWith(
      prefixIcon: widget.leadingIcon,
      suffixIcon: Icon(
        _open
            ? Icons.keyboard_arrow_up_rounded
            : Icons.keyboard_arrow_down_rounded,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textStyle = Theme.of(context).textTheme.bodyLarge;
    final selectedEntry = widget.entries
        .where((entry) => entry.value == widget.value)
        .firstOrNull;
    final displayText =
        selectedEntry?.label ?? widget.hintText ?? widget.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.enabled ? _toggleOpen : null,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              isFocused: _open,
              decoration: _fieldDeco(scheme, isDark),
              child: Text(
                displayText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle?.copyWith(
                  color: selectedEntry == null
                      ? scheme.onSurfaceVariant
                      : null,
                ),
              ),
            ),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: 6),
          Material(
            color: isDark
                ? scheme.surfaceContainerHigh
                : const Color(0xFFF5F8FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: widget.entries.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.35),
                ),
                itemBuilder: (context, index) {
                  final entry = widget.entries[index];
                  final selected = entry.value == widget.value;
                  return InkWell(
                    onTap: () => _pick(entry.value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.label,
                              style: textStyle?.copyWith(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected ? AppColors.secondary : null,
                              ),
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: AppColors.secondary,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}
