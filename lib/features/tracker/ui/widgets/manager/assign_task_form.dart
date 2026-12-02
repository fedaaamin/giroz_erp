import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_customer_catalog.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/customer_map_picker_page.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/add_checklist_task_sheet.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/assign_task_details_fields.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/assign_task_location_fields.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/customer_map_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_map_tile_layer.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_option_picker_sheet.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_option.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_primary_button.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/self_assign_mode_chips.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/task_checklist_section.dart';
import 'package:latlong2/latlong.dart';

/// Form to assign a task — supervisor or salesman self-assign.
class AssignTaskForm extends StatefulWidget {
  const AssignTaskForm({
    super.key,
    this.preselectedUserId,
    this.selfAssign = false,
  });

  final String? preselectedUserId;
  final bool selfAssign;

  @override
  State<AssignTaskForm> createState() => _AssignTaskFormState();
}

class _AssignTaskFormState extends State<AssignTaskForm> {
  final TextEditingController _titleController = TextEditingController();
  final MapController _mapController = MapController();
  final List<TaskChecklistItem> _checklist = [];
  String? _userId;
  String? _areaId;
  String? _customerId;
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _date;
  TimeOfDay? _time;
  bool _useMap = false;
  LatLng? _point;
  SelfAssignMode _selfMode = SelfAssignMode.task;

  bool get _asVisit =>
      widget.selfAssign && _selfMode == SelfAssignMode.visit;

  @override
  void initState() {
    super.initState();
    if (widget.selfAssign) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final auth = context.read<AuthCubit>().state;
        if (auth is! AuthSuccess) return;
        setState(() => _userId = auth.user.id);
      });
    } else {
      _userId = widget.preselectedUserId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _pickRep(List<RepDayStats> reps) async {
    final l10n = TrackerL10n.of(context);
    if (reps.isEmpty) {
      context.showError(l10n.pickSalesman, isAr: l10n.isAr);
      return;
    }
    final picked = await ManagerOptionPickerSheet.show<String>(
      context,
      title: l10n.salesmanRequired,
      options: [
        for (final rep in reps)
          ManagerPickerOption(
            value: rep.userId,
            title: rep.label(l10n.isAr),
            selected: rep.userId == _userId,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() => _userId = picked);
  }

  Future<void> _pickArea(List<TrackerArea> areas) async {
    final l10n = TrackerL10n.of(context);
    if (areas.isEmpty) {
      context.showError(l10n.mustPickArea, isAr: l10n.isAr);
      return;
    }
    final picked = await ManagerOptionPickerSheet.show<String>(
      context,
      title: widget.selfAssign ? l10n.areaOptionalFilter : l10n.areaRequired,
      options: [
        if (widget.selfAssign)
          ManagerPickerOption(
            value: '',
            title: l10n.allAreas,
            selected: _areaId == null,
          ),
        for (final area in areas)
          ManagerPickerOption(
            value: area.id,
            title: area.label(l10n.isAr),
            selected: area.id == _areaId,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _areaId = picked.isEmpty ? null : picked;
      _customerId = null;
    });
  }

  Future<void> _pickCustomer(List<Customer> pool) async {
    final l10n = TrackerL10n.of(context);
    if (!widget.selfAssign && _areaId == null) {
      context.showError(l10n.pickAreaFirst, isAr: l10n.isAr);
      return;
    }
    if (pool.isEmpty) {
      context.showError(l10n.mustPickCustomer, isAr: l10n.isAr);
      return;
    }
    final pickedId = await ManagerOptionPickerSheet.show<String>(
      context,
      title: l10n.customerRequired,
      options: [
        for (final customer in pool)
          ManagerPickerOption(
            value: customer.id,
            title: customer.label(l10n.isAr),
            subtitle: customer.address,
            selected: customer.id == _customerId,
          ),
      ],
    );
    if (pickedId == null || !mounted) return;
    _applyCustomer(pool.firstWhere((item) => item.id == pickedId));
  }

  void _applyCustomer(Customer customer) {
    final point = LatLng(customer.lat, customer.lng);
    setState(() {
      if (customer.areaId.isNotEmpty) _areaId = customer.areaId;
      _customerId = customer.id;
      _point = point;
      _useMap = true;
    });
    _moveMapTo(point, 15);
  }

  void _moveMapTo(LatLng point, double zoom) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_useMap) return;
      _mapController.move(point, zoom);
    });
  }

  void _toggleMap(bool enabled, List<Customer> customers) {
    final customer = customers
        .where((item) => item.id == _customerId)
        .firstOrNull;
    setState(() {
      _useMap = enabled;
      if (enabled && _point == null) {
        _point = customer == null
            ? managerMapDefaultCenter
            : LatLng(customer.lat, customer.lng);
      }
    });
    if (enabled) _moveMapTo(_point ?? managerMapDefaultCenter, 14);
  }

  Future<void> _expandMap(List<Customer> mapCustomers) async {
    final picked = await Navigator.of(context).push<Customer>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CustomerMapPickerPage(
          customers: mapCustomers,
          selectedIds: {?_customerId},
          initialCenter: _point ?? managerMapDefaultCenter,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _applyCustomer(picked);
  }

  Future<void> _addChecklistItem() async {
    final item = await AddChecklistTaskSheet.show(
      context,
      usedIds: _checklist.map((entry) => entry.id).toSet(),
    );
    if (item == null || !mounted) return;
    setState(() => _checklist.add(item));
  }

  String? _validationMessage(TrackerL10n l10n, Customer? customer) {
    if (_userId == null) return l10n.pickSalesman;
    if (!_asVisit && _titleController.text.trim().isEmpty) {
      return l10n.taskTitleRequired;
    }
    if (customer == null) return l10n.mustPickCustomer;
    final areaId = _areaId ?? customer.areaId;
    if (areaId.isEmpty) return l10n.mustPickArea;
    if (!_asVisit && _checklist.isEmpty) return l10n.mustAddChecklist;
    if (_date == null) return l10n.mustPickDate;
    if (_time == null) return l10n.mustPickTime;
    return null;
  }

  String _actorName() {
    final authState = context.read<AuthCubit>().state;
    return authState is AuthSuccess ? authState.user.displayName : '';
  }

  Future<void> _save(List<Customer> customers) async {
    final l10n = TrackerL10n.of(context);
    final customer = customers
        .where((item) => item.id == _customerId)
        .firstOrNull;
    final message = _validationMessage(l10n, customer);
    if (message != null || customer == null) {
      context.showError(message ?? '', isAr: l10n.isAr);
      return;
    }
    final tasksCubit = context.read<TrackerTasksCubit>();
    final created = await _assignTask(tasksCubit, customer, l10n);
    if (!mounted) return;
    if (created == null) {
      context.showError(tasksCubit.state.errorMessage ?? '', isAr: l10n.isAr);
      return;
    }
    final ok = widget.selfAssign
        ? (_asVisit ? l10n.selfVisitAdded : l10n.selfTaskAdded)
        : l10n.taskAdded;
    context.showOk(ok);
    Navigator.of(context).pop();
  }

  Future<AssignedTask?> _assignTask(
    TrackerTasksCubit tasksCubit,
    Customer customer,
    TrackerL10n l10n,
  ) {
    final date = _date!;
    final time = _time!;
    final title = _asVisit
        ? l10n.itineraryVisitTask(customer.label(l10n.isAr))
        : _titleController.text.trim();
    final checklist = _asVisit
        ? const <TaskChecklistItem>[]
        : List<TaskChecklistItem>.unmodifiable(_checklist);
    return tasksCubit.assignTask(
      userId: _userId!,
      title: title,
      kind: checklist.isNotEmpty
          ? checklist.first.kind
          : VisitTaskKind.check,
      createdByName: _actorName(),
      areaId: _areaId ?? customer.areaId,
      areaName: customer.areaLabel(l10n.isAr),
      customerId: customer.id,
      customerName: customer.label(l10n.isAr),
      lat: _useMap ? _point?.latitude : null,
      lng: _useMap ? _point?.longitude : null,
      checklist: checklist,
      priority: _asVisit ? TaskPriority.medium : _priority,
      dueAt: DateTime(date.year, date.month, date.day, time.hour, time.minute),
      addToJourney: true,
      fromItinerary: _asVisit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final List<RepDayStats> reps =
        context.watch<TrackerTeamCubit>().state.kpis?.reps ?? const [];
    final customers = context.watch<TrackerCustomersCubit>().state.customers;
    final busy = context.select<TrackerTasksCubit, bool>(
      (cubit) => cubit.state.busy,
    );
    final areas = TrackerCustomerCatalog.areasOf(customers);
    final areaCustomers = _areaId == null
        ? (widget.selfAssign ? customers : const <Customer>[])
        : TrackerCustomerCatalog.inArea(customers, _areaId);
    final mapCustomers = TrackerCustomerCatalog.withCoordinates(
      _areaId == null ? customers : areaCustomers,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (widget.selfAssign) ...[
          SelfAssignModeChips(
            mode: _selfMode,
            onChanged: (mode) => setState(() => _selfMode = mode),
          ),
          const SizedBox(height: 16),
        ],
        AssignTaskDetailsFields(
          repLabel: reps
              .where((rep) => rep.userId == _userId)
              .firstOrNull
              ?.label(l10n.isAr),
          onPickRep: () => _pickRep(reps),
          titleController: _titleController,
          date: _date,
          time: _time,
          onDatePicked: (value) => setState(() => _date = value),
          onTimePicked: (value) => setState(() => _time = value),
          priority: _priority,
          onPriorityChanged: (value) => setState(() => _priority = value),
          showRepPicker: !widget.selfAssign,
          showTitle: !_asVisit,
          showPriority: !_asVisit,
        ),
        const SizedBox(height: 16),
        AssignTaskLocationFields(
          areaLabel: _areaId == null
              ? (widget.selfAssign ? l10n.allAreas : null)
              : areas
                    .where((area) => area.id == _areaId)
                    .firstOrNull
                    ?.label(l10n.isAr),
          customerLabel: customers
              .where((item) => item.id == _customerId)
              .firstOrNull
              ?.label(l10n.isAr),
          hasArea: _areaId != null || widget.selfAssign,
          areaOptional: widget.selfAssign,
          onPickArea: () => _pickArea(areas),
          onPickCustomer: () => _pickCustomer(areaCustomers),
        ),
        if (!_asVisit) ...[
          const SizedBox(height: 20),
          TaskChecklistSection(
            items: _checklist,
            onAdd: _addChecklistItem,
            onRemove: (index) => setState(() => _checklist.removeAt(index)),
          ),
        ],
        const SizedBox(height: 12),
        CustomerMapSection(
          enabled: _useMap,
          onToggle: (enabled) => _toggleMap(enabled, customers),
          mapController: _mapController,
          center: _point ?? managerMapDefaultCenter,
          customers: mapCustomers,
          selectedIds: {?_customerId},
          pin: _customerId == null ? _point : null,
          onMapTap: (point) => setState(() => _point = point),
          onCustomerTap: _applyCustomer,
          onExpand: () => _expandMap(mapCustomers),
        ),
        const SizedBox(height: 24),
        ManagerPrimaryButton(
          label: l10n.saveTask,
          icon: Icons.save_outlined,
          loading: busy,
          onPressed: () => _save(customers),
        ),
      ],
    );
  }
}
