import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_option.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_option_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Bottom sheet that lists options and pops the tapped option's value.
class ManagerOptionPickerSheet<T> extends StatelessWidget {
  const ManagerOptionPickerSheet({
    super.key,
    required this.title,
    required this.options,
  });

  final String title;
  final List<ManagerPickerOption<T>> options;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<ManagerPickerOption<T>> options,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.45,
      ),
      builder: (_) =>
          ManagerOptionPickerSheet<T>(title: title, options: options),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: ManagerSectionTitle(title),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, index) => ManagerPickerOptionTile<T>(
                option: options[index],
                onTap: () => Navigator.pop(context, options[index].value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
