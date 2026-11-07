import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_filter_pill.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_filter_track.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

enum HrRequestsScope { team, mine }

class HrRequestsScopeToggle extends StatelessWidget {
  const HrRequestsScopeToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.showTeam,
    required this.showMine,
  });

  final HrRequestsScope value;
  final ValueChanged<HrRequestsScope> onChanged;
  final bool showTeam;
  final bool showMine;

  @override
  Widget build(BuildContext context) {
    if (!showTeam || !showMine) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);

    return HrRequestsFilterTrack(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      children: [
        HrRequestsFilterPill(
          label: l10n.leaveRequests,
          selected: value == HrRequestsScope.team,
          onTap: () => onChanged(HrRequestsScope.team),
        ),
        HrRequestsFilterPill(
          label: l10n.myRequestsTitle,
          selected: value == HrRequestsScope.mine,
          onTap: () => onChanged(HrRequestsScope.mine),
        ),
      ],
    );
  }
}
