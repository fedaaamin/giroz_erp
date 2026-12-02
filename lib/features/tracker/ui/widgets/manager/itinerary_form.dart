// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_state.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_itinerary_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_itinerary_state.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_customer_catalog.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/customer_map_picker_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/add_checklist_task_sheet.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/customer_map_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/itinerary_picker_fields.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/itinerary_stops_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_area_multi_picker_sheet.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_map_tile_layer.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_option_picker_sheet.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_option.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_primary_button.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Form to build a salesman's itinerary: area(s), ordered stops and per-stop tasks.
///
/// Needs [TrackerTeamCubit], [TrackerCustomersCubit] and [TrackerItineraryCubit] above it.
class ItineraryForm extends StatefulWidget {
  const ItineraryForm({super.key, this.preselectedUserId});

  final String? preselectedUserId;

  @override
  State<ItineraryForm> createState() => _ItineraryFormState();
}

class _ItineraryFormState extends State<ItineraryForm> {
  final MapController _mapController = MapController();
  bool _useMap = false;

  @override
  void initState() {
    super.initState();
    _startPreselectedRep(context.read<TrackerCustomersCubit>().state);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Waits for customers so the saved stops can be mapped to their areas.
  void _startPreselectedRep(TrackerCustomersState customersState) {
    final userId = widget.preselectedUserId;
    if (userId == null || customersState.status != TrackerLoadStatus.success)
      return;
    final itineraryCubit = context.read<TrackerItineraryCubit>();
    if (itineraryCubit.state.userId != null) return;
    itineraryCubit.selectRep(userId, customersState.customers);
  }

  Future<void> _pickRep(
    List<RepDayStats> reps,
    List<Customer> customers,
  ) async {
    final l10n = TrackerL10n.of(context);
    final selectedUserId = context.read<TrackerItineraryCubit>().state.userId;
    final pickedUserId = await ManagerOptionPickerSheet.show<String>(
      context,
      title: l10n.salesmanRequired,
      options: [
        for (final rep in reps)
          ManagerPickerOption(
            value: rep.userId,
            title: rep.label(l10n.isAr),
            selected: rep.userId == selectedUserId,
          ),
      ],
    );
    if (pickedUserId == null || !mounted) return;
    context.read<TrackerItineraryCubit>().selectRep(pickedUserId, customers);
  }

  Future<void> _pickAreas(List<TrackerArea> areas) async {
    final cubit = context.read<TrackerItineraryCubit>();
    final pickedAreaIds = await ManagerAreaMultiPickerSheet.show(
      context,
      areas: areas,
      initialAreaIds: cubit.state.areaIds,
    );
    if (pickedAreaIds == null || !mounted) return;
    cubit.setAreas(pickedAreaIds);
  }

  Future<void> _pickCustomer(List<Customer> areaCustomers) async {
    final l10n = TrackerL10n.of(context);
    if (areaCustomers.isEmpty) {
      context.showError(l10n.pickAreasFirst, isAr: l10n.isAr);
      return;
    }
    final pickedId = await ManagerOptionPickerSheet.show<String>(
      context,
      title: l10n.customerRequired,
      options: [
        for (final customer in areaCustomers)
          ManagerPickerOption(
            value: customer.id,
            title: customer.label(l10n.isAr),
            subtitle: customer.address,
            selected: false,
          ),
      ],
    );
    if (pickedId == null || !mounted) return;
    _addStop(areaCustomers.firstWhere((customer) => customer.id == pickedId));
  }

  void _addStop(Customer customer) {
    final l10n = TrackerL10n.of(context);
    final added = context.read<TrackerItineraryCubit>().addStop(customer);
    if (added) {
      context.showOk(l10n.stopAddedAddMore);
      return;
    }
    context.showError(l10n.stopAlreadyOnRoute, isAr: l10n.isAr);
  }

  Future<void> _expandMap(
    List<Customer> mapCustomers,
    Set<String> stopIds,
  ) async {
    final picked = await Navigator.of(context).push<Customer>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CustomerMapPickerPage(
          customers: mapCustomers,
          selectedIds: stopIds,
          initialCenter: managerMapDefaultCenter,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _addStop(picked);
  }

  Future<void> _addChecklistItem(int stopIndex) async {
    final cubit = context.read<TrackerItineraryCubit>();
    final usedIds = cubit.state.stops[stopIndex].checklist
        .map((item) => item.id)
        .toSet();
    final item = await AddChecklistTaskSheet.show(context, usedIds: usedIds);
    if (item == null || !mounted) return;
    cubit.addChecklistItem(stopIndex, item);
  }

  String? _validationMessage(TrackerL10n l10n, TrackerItineraryState state) {
    if (state.userId == null) return l10n.pickSalesman;
    if (state.stops.isEmpty) return l10n.mustAddStop;
    return null;
  }

  Future<void> _save(List<Customer> customers) async {
    final l10n = TrackerL10n.of(context);
    final cubit = context.read<TrackerItineraryCubit>();
    final message = _validationMessage(l10n, cubit.state);
    if (message != null) {
      context.showError(message, isAr: l10n.isAr);
      return;
    }
    final authState = context.read<AuthCubit>().state;
    final saved = await cubit.save(
      customers: customers,
      createdByName: authState is AuthSuccess ? authState.user.displayName : '',
      isAr: l10n.isAr,
      visitTitleFor: l10n.itineraryVisitTask,
    );
    if (!mounted) return;
    if (!saved) {
      context.showError(cubit.state.errorMessage ?? '', isAr: l10n.isAr);
      return;
    }
    context.showOk(l10n.itinerarySaved);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final List<RepDayStats> reps =
        context.watch<TrackerTeamCubit>().state.kpis?.reps ?? const [];
    final customers = context.watch<TrackerCustomersCubit>().state.customers;
    final itinerary = context.watch<TrackerItineraryCubit>().state;
    final areas = TrackerCustomerCatalog.areasOf(customers);
    final areaCustomers = TrackerCustomerCatalog.inAreas(
      customers,
      itinerary.areaIds,
    );
    final mapCustomers = TrackerCustomerCatalog.withCoordinates(areaCustomers);
    final stopIds = itinerary.stops.map((stop) => stop.customerId).toSet();
    final selectedAreaNames = areas
        .where((area) => itinerary.areaIds.contains(area.id))
        .map((area) => area.label(l10n.isAr))
        .join('، ');

    return BlocListener<TrackerCustomersCubit, TrackerCustomersState>(
      listener: (_, customersState) => _startPreselectedRep(customersState),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            l10n.itineraryPickHint,
            style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
          ),
          const SizedBox(height: 16),
          ItineraryPickerFields(
            repLabel: reps
                .where((rep) => rep.userId == itinerary.userId)
                .firstOrNull
                ?.label(l10n.isAr),
            areasLabel: selectedAreaNames,
            hasAreas: itinerary.areaIds.isNotEmpty,
            onPickRep: () => _pickRep(reps, customers),
            onPickAreas: () => _pickAreas(areas),
            onPickCustomer: () => _pickCustomer(areaCustomers),
          ),
          const SizedBox(height: 12),
          CustomerMapSection(
            enabled: _useMap,
            onToggle: (enabled) => setState(() => _useMap = enabled),
            mapController: _mapController,
            center: managerMapDefaultCenter,
            customers: mapCustomers,
            selectedIds: stopIds,
            onMapTap: (_) {},
            onCustomerTap: _addStop,
            onExpand: () => _expandMap(mapCustomers, stopIds),
          ),
          const SizedBox(height: 16),
          ManagerSectionTitle(
            '${l10n.itineraryStops} (${itinerary.stops.length})',
          ),
          const SizedBox(height: 8),
          ItineraryStopsSection(
            state: itinerary,
            customers: customers,
            onMove: context.read<TrackerItineraryCubit>().moveStop,
            onRemove: context.read<TrackerItineraryCubit>().removeStop,
            onAddChecklistItem: _addChecklistItem,
            onRemoveChecklistItem: context
                .read<TrackerItineraryCubit>()
                .removeChecklistItem,
          ),
          const SizedBox(height: 12),
          ManagerPrimaryButton(
            label: l10n.saveItinerary,
            icon: Icons.save_outlined,
            loading: itinerary.saving,
            onPressed: () => _save(customers),
          ),
        ],
      ),
    );
  }
}
