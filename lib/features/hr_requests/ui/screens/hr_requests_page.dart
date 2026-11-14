import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_view.dart';

class HrRequestsPage extends StatelessWidget {
  const HrRequestsPage({
    super.key,
    this.onHome,
    this.onAvatar,
    this.showAppBar = true,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<TeamRequestsCubit>()
            ..loadFilterLookups()
            ..load(),
        ),
        BlocProvider(create: (_) => sl<MyRequestsCubit>()..bootstrap()),
      ],
      child: HrRequestsView(
        onHome: onHome,
        onAvatar: onAvatar,
        showAppBar: showAppBar,
      ),
    );
  }
}
