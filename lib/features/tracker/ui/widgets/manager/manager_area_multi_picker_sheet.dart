import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_customer_catalog.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Checkbox list of areas. Pops the chosen set of area ids.
class ManagerAreaMultiPickerSheet extends StatefulWidget {
  const ManagerAreaMultiPickerSheet({
    super.key,
    required this.areas,
    required this.initialAreaIds,
  });

  final List<TrackerArea> areas;
  final Set<String> initialAreaIds;

  static Future<Set<String>?> show(
    BuildContext context, {
    required List<TrackerArea> areas,
    required Set<String> initialAreaIds,
  }) {
    return showModalBottomSheet<Set<String>>(
      context: context,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.55,
      ),
      builder: (_) => ManagerAreaMultiPickerSheet(
        areas: areas,
        initialAreaIds: initialAreaIds,
      ),
    );
  }

  @override
  State<ManagerAreaMultiPickerSheet> createState() =>
      _ManagerAreaMultiPickerSheetState();
}

class _ManagerAreaMultiPickerSheetState
    extends State<ManagerAreaMultiPickerSheet> {
  late final Set<String> _draftAreaIds = {...widget.initialAreaIds};

  void _toggle(String areaId, bool? checked) {
    setState(() {
      if (checked == true) {
        _draftAreaIds.add(areaId);
      } else {
        _draftAreaIds.remove(areaId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: ManagerSectionTitle(l10n.mustPickAreas),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.areas.length,
              itemBuilder: (context, index) {
                final area = widget.areas[index];
                return CheckboxListTile(
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _draftAreaIds.contains(area.id),
                  title: Text(area.label(l10n.isAr)),
                  onChanged: (checked) => _toggle(area.id, checked),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton(
              onPressed: _draftAreaIds.isEmpty
                  ? null
                  : () => Navigator.pop(context, {..._draftAreaIds}),
              child: Text(l10n.confirmAreas),
            ),
          ),
        ],
      ),
    );
  }
}
