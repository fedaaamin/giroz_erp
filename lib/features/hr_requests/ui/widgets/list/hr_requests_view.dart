import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_category_toggle.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_list_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/team_requests_filter_result.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/team_requests_filter_sheet.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Manager team requests view (no Mine scope).
class HrRequestsView extends StatefulWidget {
  const HrRequestsView({
    super.key,
    this.onHome,
    this.onAvatar,
    this.showAppBar = true,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final bool showAppBar;

  @override
  State<HrRequestsView> createState() => _HrRequestsViewState();
}

class _HrRequestsViewState extends State<HrRequestsView> {
  HrRequestCategory _category = HrRequestCategory.leave;

  Future<void> _openTeamFilters(BuildContext context) async {
    final cubit = context.read<TeamRequestsCubit>();
    if (!cubit.state.lookupsLoaded) {
      await cubit.loadFilterLookups(force: true);
    }
    if (!context.mounted) return;
    final state = cubit.state;
    final result = await showModalBottomSheet<TeamRequestsFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: TeamRequestsFilterSheet(
          employeeId: state.employeeId,
          requestTypeId: state.requestTypeId,
          statusId: state.statusId,
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.reset) {
      await cubit.resetFilters();
      return;
    }
    await cubit.applyFilters(
      employeeId: result.employeeId,
      requestTypeId: result.requestTypeId,
      statusId: result.statusId,
    );
  }

  void _openAvatar(BuildContext context) {
    final fallback = widget.onAvatar;
    if (fallback != null) {
      fallback();
      return;
    }
    Navigator.of(context).push(
      AppPageRoute<void>(builder: (_) => const ProfilePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        if (widget.showAppBar)
          BlocBuilder<TeamRequestsCubit, TeamRequestsState>(
            buildWhen: (p, n) => p.hasActiveFilters != n.hasActiveFilters,
            builder: (context, state) {
              return HrModuleAppBar(
                onHome: widget.onHome,
                title: l10n.hrRequestsTitle,
                onFilter: () => _openTeamFilters(context),
                filterActive: state.hasActiveFilters,
                onAvatar: () => _openAvatar(context),
              );
            },
          ),
        HrRequestsCategoryToggle(
          value: _category,
          onChanged: (next) => setState(() => _category = next),
        ),
        Expanded(
          child: HrRequestsListBody(category: _category),
        ),
      ],
    );
  }
}
