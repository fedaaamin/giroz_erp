import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/routing/app_tab_switcher.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/crm_nav_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/features/crm/ui/screens/crm_deleted_leads_page.dart';
import 'package:giroz_erp/features/crm/ui/screens/crm_leads_page.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/crm_analytics_body.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/crm_analytics_top_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/design/crm_bottom_nav.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAnalyticsPage extends StatelessWidget {
  const CrmAnalyticsPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<CrmCubit>()..load();
        final claims = context.read<ClaimsCubit>().state;
        final tab = CrmNavAccess.resolveTab(claims, ModuleDeepLink.consumeCrm());
        if (tab != 0) cubit.setBottomNavIndex(tab);
        return cubit;
      },
      child: _CrmAnalyticsView(onBack: onBack),
    );
  }
}

class _CrmAnalyticsView extends StatelessWidget {
  const _CrmAnalyticsView({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<ClaimsCubit, ClaimsState>(
      listenWhen: (prev, next) =>
          prev.claimCodes != next.claimCodes || prev.status != next.status,
      listener: (context, claims) {
        final crm = context.read<CrmCubit>();
        final resolved = CrmNavAccess.resolveTab(claims, crm.state.bottomNavIndex);
        if (resolved != crm.state.bottomNavIndex) {
          crm.setBottomNavIndex(resolved);
        }
      },
      child: BlocBuilder<ClaimsCubit, ClaimsState>(
        buildWhen: (prev, next) =>
            prev.claimCodes != next.claimCodes || prev.status != next.status,
        builder: (context, claims) {
          final visibleTabs = CrmNavAccess.visibleTabs(claims);

          return BlocBuilder<CrmCubit, CrmState>(
            builder: (context, state) {
              final index = CrmNavAccess.resolveTab(claims, state.bottomNavIndex);

              return AppScaffoldBackground(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  body: AppTabSwitcher(
                    child: KeyedSubtree(
                      key: ValueKey<int>(index),
                      child: switch (index) {
                        CrmNavAccess.leadsTab => CrmLeadsPage(
                            onHome: onBack,
                          ),
                        CrmNavAccess.deletedLeadsTab => CrmDeletedLeadsPage(
                            onHome: onBack,
                            onBackToCrm: () => context
                                .read<CrmCubit>()
                                .setBottomNavIndex(
                                  CrmNavAccess.resolveTab(
                                    claims,
                                    CrmNavAccess.leadsTab,
                                  ),
                                ),
                          ),
                        _ => Column(
                            children: [
                              CrmAnalyticsTopBar(
                                onHome: onBack,
                                onNotifications: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.notifications),
                                    ),
                                  );
                                },
                                onAvatar: () {
                                  Navigator.of(context).push(
                                    AppPageRoute<void>(
                                      builder: (_) => const ProfilePage(),
                                    ),
                                  );
                                },
                              ),
                              Expanded(
                                child: CrmAnalyticsBody(state: state),
                              ),
                            ],
                          ),
                      },
                    ),
                  ),
                  bottomNavigationBar: CrmBottomNav(
                    index: index,
                    visibleTabs: visibleTabs,
                    onChanged: context.read<CrmCubit>().setBottomNavIndex,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
