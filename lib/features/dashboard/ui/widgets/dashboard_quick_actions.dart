import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_state.dart';
import 'package:giroz_erp/features/dashboard/data/models/dashboard_home_module.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/crm/ui/screens/add_lead_page.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/settings/data/models/favorite_dashboard_type.dart';
import 'package:giroz_erp/features/settings/ui/widgets/quick_action_menu_bottom_sheet.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DashboardQuickActionsRow extends StatelessWidget {
  const DashboardQuickActionsRow({
    super.key,
    required this.enabled,
    required this.onOpenModule,
  });

  static const _blue = AppColors.secondary;
  static const _teal = AppColors.accentGreen;

  final List<QuickActionType> enabled;
  final void Function(int moduleIndex, {int tab}) onOpenModule;

  Future<void> _openAddLead(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final crm = sl<CrmRepository>();

    var salesPeople = const <CrmLookupModel>[];
    var customers = const <CrmLookupModel>[];
    var campaigns = const <CrmCampaignLookup>[];
    var outsideChannels = const <CrmLookupModel>[];
    var leadSources = const <CrmLookupModel>[];
    try {
      final lookups = await crm.getLeadLookups();
      salesPeople = lookups.salesUsers;
      customers = lookups.customers;
      leadSources = lookups.leadSourceLookUp;
      final campaignLookups = await crm.getCampaignLookups();
      campaigns = campaignLookups.campaigns;
      outsideChannels = campaignLookups.outsideChannels;
    } catch (_) {}

    if (!context.mounted) return;

    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          salesPeople: salesPeople,
          customers: customers,
          campaigns: campaigns,
          outsideChannels: outsideChannels,
          leadSources: leadSources,
          onCreated: (lead) async {
            await crm.addLead(lead);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.crmLeadCreated)));
          },
        ),
      ),
    );
  }

  IconData _iconFor(QuickActionType type) {
    return switch (type) {
      QuickActionType.crmDashboard => Icons.dashboard_outlined,
      QuickActionType.crmLeads => Icons.handshake_outlined,
      QuickActionType.crmDeletedLeads => Icons.person_off_outlined,
      QuickActionType.crmTickets => Icons.confirmation_number_outlined,
      QuickActionType.crmFeedback => Icons.rate_review_outlined,
      QuickActionType.newLead => Icons.person_add_alt_1_outlined,
      QuickActionType.salesDashboard => Icons.show_chart_rounded,
      QuickActionType.quotations => Icons.request_quote_outlined,
      QuickActionType.salesOrders => Icons.shopping_bag_outlined,
      QuickActionType.deliveries => Icons.local_shipping_outlined,
      QuickActionType.returns => Icons.assignment_return_outlined,
      QuickActionType.newSalesOrder => Icons.add_shopping_cart_outlined,
      QuickActionType.hrDashboard => Icons.grid_view_rounded,
      QuickActionType.employees => Icons.badge_outlined,
      QuickActionType.attendance => Icons.fingerprint,
      QuickActionType.kpi => Icons.analytics_outlined,
      QuickActionType.hrRequests => Icons.pending_actions_outlined,
      QuickActionType.allTasks => Icons.view_list_outlined,
      QuickActionType.kanban => Icons.view_kanban_outlined,
      QuickActionType.calendar => Icons.calendar_today_outlined,
      QuickActionType.taskDashboard => Icons.dashboard_outlined,
      QuickActionType.newTask => Icons.add_task_outlined,
      QuickActionType.trackerMap => Icons.map_outlined,
      QuickActionType.trackerJourney => Icons.route_outlined,
      QuickActionType.trackerTasks => Icons.task_alt_outlined,
      QuickActionType.trackerApprovals => Icons.approval_outlined,
      QuickActionType.trackerDayStart => Icons.play_circle_outline,
    };
  }

  Color _colorFor(QuickActionType type) {
    return switch (type.category) {
      QuickActionCategory.sales => _blue,
      QuickActionCategory.crm => _blue,
      QuickActionCategory.taskManagement => _teal,
      QuickActionCategory.hr => _teal,
      QuickActionCategory.tracker => _teal,
    };
  }

  VoidCallback _onTap(BuildContext context, QuickActionType type) {
    return switch (type) {
      QuickActionType.newLead => () => _openAddLead(context),
      QuickActionType.newSalesOrder => () {
        ModuleDeepLink.openSalesOrderCreate = true;
        onOpenModule(type.moduleIndex, tab: type.moduleTabIndex);
      },
      QuickActionType.newTask => () {
        ModuleDeepLink.openTaskCreate = true;
        onOpenModule(type.moduleIndex, tab: type.moduleTabIndex);
      },
      _ => () => onOpenModule(type.moduleIndex, tab: type.moduleTabIndex),
    };
  }

  bool _isAllowed(
    ClaimsCubit claims,
    CompanyConfigState config,
    QuickActionType type,
  ) {
    final module = DashboardHomeModule.forNavIndex(type.moduleIndex);
    if (module != null && !module.isEnabled(config.modules, claims.state)) {
      return false;
    }
    if (type.category != QuickActionCategory.crm) return true;
    if (!claims.canAccessCrmModule) return false;
    return switch (type) {
      QuickActionType.crmDashboard => claims.allows(
        GirozClaim.customerleaddashboard,
      ),
      QuickActionType.crmLeads ||
      QuickActionType.newLead => claims.allows(GirozClaim.customerlead),
      QuickActionType.crmDeletedLeads => claims.allows(
        GirozClaim.canSeeDeletedLeads,
      ),
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<CompanyConfigCubit, CompanyConfigState>(
      buildWhen: (prev, next) => prev.modules != next.modules,
      builder: (context, config) {
        return BlocBuilder<ClaimsCubit, ClaimsState>(
          buildWhen: (prev, next) =>
              prev.claimCodes != next.claimCodes || prev.status != next.status,
          builder: (context, _) {
            final claims = context.read<ClaimsCubit>();
            final visible = [
              for (final action in enabled)
                if (_isAllowed(claims, config, action)) action,
            ];

            if (visible.isEmpty) {
              return Text(l10n.quickActionsEmpty);
            }

            return SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: visible.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final action = visible[index];
                  return DashboardQuickActionChip(
                    label: quickActionLabel(context, action),
                    icon: _iconFor(action),
                    color: _colorFor(action),
                    onTap: _onTap(context, action),
                    emphasized:
                        action == QuickActionType.newLead ||
                        action == QuickActionType.newSalesOrder ||
                        action == QuickActionType.newTask,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class DashboardQuickActionChip extends StatelessWidget {
  const DashboardQuickActionChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: emphasized
                    ? AppColors.secondaryBright
                    : color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                boxShadow: emphasized
                    ? [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Icon(icon, color: emphasized ? Colors.white : color),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
