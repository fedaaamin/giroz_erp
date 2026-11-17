import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_view.dart';

/// Employee HR KPI tab — cycles from `GET /api/kpi-scores` listed directly.
class EmployeeKpiPage extends StatelessWidget {
  const EmployeeKpiPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<KpiScoresCubit>()..load(),
      child: EmployeeKpiView(onHome: onHome, onAvatar: onAvatar),
    );
  }
}
