import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_filters_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_filters_state.dart';

typedef HrDashboardFiltersReady = void Function(
  HrDashboardFilterLookups lookups,
);

typedef HrDashboardFiltersBuilder = Widget Function(
  BuildContext context,
  HrDashboardFilterLookups lookups,
);

/// Loads [HrDashboardFiltersCubit] and exposes lookups when ready.
class HrDashboardFiltersGate extends StatefulWidget {
  const HrDashboardFiltersGate({
    super.key,
    required this.builder,
    this.onReady,
  });

  final HrDashboardFiltersBuilder builder;
  final HrDashboardFiltersReady? onReady;

  @override
  State<HrDashboardFiltersGate> createState() => _HrDashboardFiltersGateState();
}

class _HrDashboardFiltersGateState extends State<HrDashboardFiltersGate> {
  late final HrDashboardFiltersCubit _filtersCubit;

  @override
  void initState() {
    super.initState();
    _filtersCubit = sl<HrDashboardFiltersCubit>()..load();
  }

  @override
  void dispose() {
    _filtersCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _filtersCubit,
      child: BlocConsumer<HrDashboardFiltersCubit, HrDashboardFiltersState>(
        listener: (context, state) {
          if (state.status == HrDashboardFiltersStatus.ready) {
            widget.onReady?.call(state.lookups);
          }
        },
        builder: (context, state) {
          if (state.status == HrDashboardFiltersStatus.loading ||
              state.status == HrDashboardFiltersStatus.initial) {
            return const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (state.status == HrDashboardFiltersStatus.failure) {
            return SizedBox(
              height: 180,
              child: Center(
                child: Text(
                  state.errorMessage ?? 'Failed to load dashboard filters',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return widget.builder(context, state.lookups);
        },
      ),
    );
  }
}
