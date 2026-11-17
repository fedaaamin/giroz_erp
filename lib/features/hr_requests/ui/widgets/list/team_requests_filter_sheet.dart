import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/team_requests_filter_form.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/team_requests_filter_result.dart';

class TeamRequestsFilterSheet extends StatefulWidget {
  const TeamRequestsFilterSheet({
    super.key,
    this.employeeId,
    this.requestTypeId,
    this.statusId,
  });

  final String? employeeId;
  final int? requestTypeId;
  final int? statusId;

  @override
  State<TeamRequestsFilterSheet> createState() => _TeamRequestsFilterSheetState();
}

class _TeamRequestsFilterSheetState extends State<TeamRequestsFilterSheet> {
  String? _employeeId;
  int? _requestTypeId;
  int? _statusId;

  @override
  void initState() {
    super.initState();
    _employeeId = widget.employeeId;
    _requestTypeId = widget.requestTypeId;
    _statusId = widget.statusId;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeamRequestsCubit, TeamRequestsState>(
      builder: (context, state) {
        final employeeId = _safeEmployeeId(
          state.lookups.employees,
          _employeeId,
        );
        final requestTypeId = _safeIdNameId(
          state.lookups.requestTypes,
          _requestTypeId,
        );
        final statusId = _safeIdNameId(
          state.lookups.statuses,
          _statusId,
        );

        return RequestsFilterSheetShell(
          lookupsLoading: state.lookupsLoading,
          onReset: () => Navigator.pop(
            context,
            const TeamRequestsFilterResult(reset: true),
          ),
          onApply: () => Navigator.pop(
            context,
            TeamRequestsFilterResult(
              employeeId: employeeId,
              requestTypeId: requestTypeId,
              statusId: statusId,
            ),
          ),
          child: TeamRequestsFilterForm(
            lookups: state.lookups,
            employeeId: employeeId,
            requestTypeId: requestTypeId,
            statusId: statusId,
            onEmployeeChanged: (value) => setState(() => _employeeId = value),
            onRequestTypeChanged: (value) =>
                setState(() => _requestTypeId = value),
            onStatusChanged: (value) => setState(() => _statusId = value),
          ),
        );
      },
    );
  }
}

String? _safeEmployeeId(
  List<HrDashboardEmployeeLookup> items,
  String? id,
) {
  if (id == null || id.trim().isEmpty) return null;
  for (final item in items) {
    if (item.id == id) return id;
  }
  return null;
}

int? _safeIdNameId(List<HrDashboardIdName> items, int? id) {
  if (id == null) return null;
  for (final item in items) {
    if (item.id == id) return id;
  }
  return null;
}
