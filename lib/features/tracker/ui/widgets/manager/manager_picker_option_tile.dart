import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_option.dart';

class ManagerPickerOptionTile<T> extends StatelessWidget {
  const ManagerPickerOptionTile({
    super.key,
    required this.option,
    required this.onTap,
  });

  final ManagerPickerOption<T> option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      onTap: onTap,
      title: Row(
        children: [
          Expanded(
            child: Text(
              option.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (option.badge.isNotEmpty)
            Text(
              option.badge,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: TrackerColors.danger,
              ),
            ),
        ],
      ),
      subtitle: option.subtitle.isEmpty
          ? null
          : Text(
              option.subtitle,
              style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
            ),
      trailing: option.selected
          ? Icon(Icons.check, color: TrackerColors.primary)
          : null,
    );
  }
}
