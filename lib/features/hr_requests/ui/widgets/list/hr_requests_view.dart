import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/claims/hr_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_category_toggle.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_list_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_scope_toggle.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_search_sheet.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/my_requests_view.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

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
  HrRequestsScope _scope = HrRequestsScope.team;
  HrRequestCategory _category = HrRequestCategory.leave;

  Future<void> _openTeamSearch(BuildContext context) async {
    final cubit = context.read<TeamRequestsCubit>();
    final applied = await showHrRequestsSearchSheet(
      context: context,
      initialQuery: cubit.state.query,
    );
    if (!context.mounted || applied == null) return;
    cubit.setQuery(applied);
  }

  Future<void> _openMySearch(BuildContext context) async {
    final cubit = context.read<MyRequestsCubit>();
    final l10n = AppLocalizations.of(context);
    final applied = await showHrRequestsSearchSheet(
      context: context,
      initialQuery: cubit.state.query,
      hintText: l10n.searchByRequestTypeOrId,
    );
    if (!context.mounted || applied == null) return;
    cubit.setQuery(applied);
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
    final claims = context.watch<ClaimsCubit>().state;
    final showTeam = HrClaimAccess.canSeeLeaveRequests(claims);
    final showMine = HrClaimAccess.canSeeMyRequests(claims);

    final scope = !_resolveScopeValid(_scope, showTeam, showMine)
        ? _defaultScope(showTeam, showMine)
        : _scope;

    final auth = context.watch<AuthCubit>().state;
    final employeeName = auth is AuthSuccess ? auth.user.displayName : '';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center ,
      children: [
        if (widget.showAppBar) _buildAppBar(context, l10n, scope),
        HrRequestsScopeToggle(
          value: scope,
          showTeam: showTeam,
          showMine: showMine,
          onChanged: (next) => setState(() => _scope = next),
        ),
        HrRequestsCategoryToggle(
          value: _category,
          onChanged: (next) => setState(() => _category = next),
        ),
        Expanded(
          child: scope == HrRequestsScope.mine
              ? MyRequestsView(
                  employeeName: employeeName,
                  category: _category,
                  onHome: widget.onHome,
                  onAvatar: widget.onAvatar,
                  showAppBar: false,
                )
              : HrRequestsListBody(category: _category),
        ),
      ],
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
    HrRequestsScope scope,
  ) {
    if (scope == HrRequestsScope.mine) {
      return BlocBuilder<MyRequestsCubit, MyRequestsState>(
        buildWhen: (p, n) => p.query != n.query,
        builder: (context, state) {
          return HrModuleAppBar(
            onHome: widget.onHome,
            title: l10n.hrRequestsTitle,
            onSearch: () => _openMySearch(context),
            searchActive: state.query.trim().isNotEmpty,
            onAvatar: () => _openAvatar(context),
          );
        },
      );
    }

    return BlocBuilder<TeamRequestsCubit, TeamRequestsState>(
      buildWhen: (p, n) => p.query != n.query,
      builder: (context, state) {
        return HrModuleAppBar(
          onHome: widget.onHome,
          title: l10n.hrRequestsTitle,
          onSearch: () => _openTeamSearch(context),
          searchActive: state.query.isNotEmpty,
          onAvatar: () => _openAvatar(context),
        );
      },
    );
  }

  static bool _resolveScopeValid(
    HrRequestsScope scope,
    bool showTeam,
    bool showMine,
  ) {
    return switch (scope) {
      HrRequestsScope.team => showTeam,
      HrRequestsScope.mine => showMine,
    };
  }

  static HrRequestsScope _defaultScope(bool showTeam, bool showMine) {
    if (showTeam) return HrRequestsScope.team;
    return HrRequestsScope.mine;
  }
}
