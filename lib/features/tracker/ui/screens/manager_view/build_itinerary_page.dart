import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_itinerary_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/itinerary_form.dart';

/// Supervisor screen to build a salesman's itinerary (stops and per-stop tasks).
class BuildItineraryPage extends StatelessWidget {
  const BuildItineraryPage({super.key, this.preselectedUserId});

  final String? preselectedUserId;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TrackerTeamCubit>()..load()),
        BlocProvider(
          create: (_) =>
              TrackerCustomersCubit(repository: sl<TrackerRepo>())..load(),
        ),
        BlocProvider(
          create: (_) => TrackerItineraryCubit(repository: sl<TrackerRepo>()),
        ),
      ],
      child: TrackerNestedScaffold(
        title: l10n.buildItinerary,
        body: ItineraryForm(preselectedUserId: preselectedUserId),
      ),
    );
  }
}
