import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_details_view.dart';

class ManagerKpiDetailsPage extends StatelessWidget {
  const ManagerKpiDetailsPage({super.key, required this.scoreId});

  final String scoreId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ManagerKpiScoreDetailCubit>()..load(scoreId),
      child: const ManagerKpiDetailsView(),
    );
  }
}
