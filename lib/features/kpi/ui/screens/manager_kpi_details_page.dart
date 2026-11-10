import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/kpi_score_details_view.dart';

class ManagerKpiDetailsPage extends StatelessWidget {
  const ManagerKpiDetailsPage({super.key, required this.scoreId});

  final String scoreId;

  @override
  Widget build(BuildContext context) {
    final repository = sl<ManagerKpiRepository>();
    return BlocProvider(
      create: (_) => KpiScoreDetailCubit(
        fetchDetail: repository.getScoreDetail,
        saveDetail: repository.saveScoreDetail,
        confirmDetail: repository.confirmScoreDetail,
      )..load(scoreId),
      child: const KpiScoreDetailsView(isManagerReview: true),
    );
  }
}
