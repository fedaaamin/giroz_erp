import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_filter_form.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_filter_result.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_sheet_shell.dart';

class MyRequestsFilterSheet extends StatefulWidget {
  const MyRequestsFilterSheet({
    super.key,
    this.fromDate,
    this.requestTypeId,
    this.statusId,
  });

  final DateTime? fromDate;
  final int? requestTypeId;
  final int? statusId;

  @override
  State<MyRequestsFilterSheet> createState() => _MyRequestsFilterSheetState();
}

class _MyRequestsFilterSheetState extends State<MyRequestsFilterSheet> {
  DateTime? _fromDate;
  int? _requestTypeId;
  int? _statusId;

  @override
  void initState() {
    super.initState();
    _fromDate = widget.fromDate;
    _requestTypeId = widget.requestTypeId;
    _statusId = widget.statusId;
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() => _fromDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyRequestsCubit, MyRequestsState>(
      builder: (context, state) {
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
            const MyRequestsFilterResult(reset: true),
          ),
          onApply: () => Navigator.pop(
            context,
            MyRequestsFilterResult(
              fromDate: _fromDate,
              requestTypeId: requestTypeId,
              statusId: statusId,
            ),
          ),
          child: MyRequestsFilterForm(
            lookups: state.lookups,
            fromDate: _fromDate,
            requestTypeId: requestTypeId,
            statusId: statusId,
            onPickFromDate: _pickFromDate,
            onRequestTypeChanged: (value) =>
                setState(() => _requestTypeId = value),
            onStatusChanged: (value) => setState(() => _statusId = value),
          ),
        );
      },
    );
  }
}

Future<void> openMyRequestsFilterSheet(BuildContext context) async {
  final cubit = context.read<MyRequestsCubit>();
  if (!cubit.state.lookupsLoaded) {
    await cubit.loadFilterLookups(force: true);
  }
  if (!context.mounted) return;
  final state = cubit.state;
  final result = await showModalBottomSheet<MyRequestsFilterResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: MyRequestsFilterSheet(
        fromDate: state.fromDate,
        requestTypeId: state.filterRequestTypeId,
        statusId: state.filterStatusId,
      ),
    ),
  );
  if (result == null || !context.mounted) return;
  if (result.reset) {
    await cubit.showAll();
    return;
  }
  await cubit.applyFilters(
    fromDate: result.fromDate,
    requestTypeId: result.requestTypeId,
    statusId: result.statusId,
    clearFromDate: result.fromDate == null,
    clearRequestType: result.requestTypeId == null,
    clearStatus: result.statusId == null,
  );
}

int? _safeIdNameId(List<HrDashboardIdName> items, int? id) {
  if (id == null) return null;
  for (final item in items) {
    if (item.id == id) return id;
  }
  return null;
}
