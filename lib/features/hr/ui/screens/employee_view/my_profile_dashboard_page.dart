import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/hr/logic/cubit/profile/profile_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_view.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyProfileDashboardPage extends StatelessWidget {
  const MyProfileDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => sl<ProfileDashboardCubit>()..load(),
      child: AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              HrModuleAppBar(
                onHome: () => Navigator.of(context).maybePop(),
                title: l10n.dashboard,
              ),
              const Expanded(child: MyProfileDashboardView()),
            ],
          ),
        ),
      ),
    );
  }
}
