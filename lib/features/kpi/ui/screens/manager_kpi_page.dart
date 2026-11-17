import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_list_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_list_view.dart';

class ManagerKpiPage extends StatelessWidget {
  const ManagerKpiPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = sl<ManagerKpiListCubit>();
            cubit.loadFilterLookups();
            cubit.load();
            return cubit;
          },
        ),
        BlocProvider(create: (_) => sl<KpiScoresCubit>()..load()),
      ],
      child: ManagerKpiListView(onHome: onHome, onAvatar: onAvatar),
    );
  }
}
