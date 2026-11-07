import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/kpi_score_details_view.dart';

class EmployeeKpiDetailsPage extends StatelessWidget {
  const EmployeeKpiDetailsPage({super.key, required this.scoreId});

  final String scoreId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<KpiScoreDetailCubit>()..load(scoreId),
      child: const KpiScoreDetailsView(),
    );
  }
}
