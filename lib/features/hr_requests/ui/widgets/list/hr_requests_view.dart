import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/create/hr_requests_mock_create_sheet.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_req_text.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_list_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_search_sheet.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';

class HrRequestsView extends StatelessWidget {
  const HrRequestsView({
    super.key,
    this.onHome,
    this.onAvatar,
    this.showAppBar = true,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final bool showAppBar;

  Future<void> _openSearch(BuildContext context) async {
    final cubit = context.read<TeamRequestsCubit>();
    final applied = await showHrRequestsSearchSheet(
      context: context,
      initialQuery: cubit.state.query,
    );
    if (!context.mounted || applied == null) return;
    cubit.setQuery(applied);
  }

  Future<void> _openAdd(BuildContext context) async {
    final created = await showHrRequestsMockCreateSheet(context: context);
    if (created == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(hrReqText(context, 'Request submitted')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showAppBar)
          BlocBuilder<TeamRequestsCubit, TeamRequestsState>(
            buildWhen: (p, n) => p.query != n.query,
            builder: (context, state) {
              return HrModuleAppBar(
                onHome: onHome,
                title: hrReqText(context, 'HR Requests'),
                onSearch: () => _openSearch(context),
                searchActive: state.query.isNotEmpty,
                onAvatar: onAvatar ??
                    () {
                      Navigator.of(context).push(
                        AppPageRoute<void>(
                          builder: (_) => const ProfilePage(),
                        ),
                      );
                    },
              );
            },
          ),
        Expanded(
          child: Stack(
            children: [
              const HrRequestsListBody(),
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton(
                  heroTag: null,
                  onPressed: () => _openAdd(context),
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  child: const Icon(Icons.add_rounded, size: 28),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
