import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/crm/presentation/pages/add_lead_page.dart';
import 'package:giroz_erp/features/settings/domain/favorite_dashboard_type.dart';
import 'package:giroz_erp/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DashboardQuickActionsRow extends StatelessWidget {
  const DashboardQuickActionsRow({
    super.key,
    required this.enabled,
    required this.onOpenModule,
  });

  static const _blue = AppColors.secondary;
  static const _teal = AppColors.accentGreen;

  final Set<QuickActionType> enabled;
  final ValueChanged<int> onOpenModule;

  Future<void> _openAddLead(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final addLead = sl<AddLead>();
    final getLeads = sl<GetLeads>();

    var salesPeople = const <String>[];
    try {
      final leads = await getLeads();
      salesPeople = leads
          .map((e) => e.owner)
          .where((e) => e.trim().isNotEmpty)
          .toSet()
          .toList(growable: false);
    } catch (_) {
      // Keep empty salesperson list if CRM data is unavailable.
    }

    if (!context.mounted) return;

    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          salesPeople: salesPeople,
          onCreated: (lead) async {
            await addLead(lead);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.crmLeadCreated)));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final actions = <(QuickActionType, String, IconData, Color, VoidCallback)>[
      (
        QuickActionType.newLead,
        l10n.newLead,
        Icons.person_add_alt_1_outlined,
        _blue,
        () => _openAddLead(context),
      ),
      (
        QuickActionType.newTask,
        l10n.taskAction,
        Icons.checklist_rtl,
        _teal,
        () => onOpenModule(3),
      ),
      (
        QuickActionType.attendance,
        l10n.attendanceAction,
        Icons.fingerprint,
        _teal,
        () => onOpenModule(2),
      ),
      (
        QuickActionType.payroll,
        l10n.payrollAction,
        Icons.payments_outlined,
        const Color(0xFF2E7D32),
        () => onOpenModule(2),
      ),
      (
        QuickActionType.more,
        l10n.more,
        Icons.more_horiz,
        _blue,
        () {},
      ),
    ].where((a) => enabled.contains(a.$1)).toList();

    if (actions.isEmpty) {
      return Text(l10n.noResults);
    }

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final action = actions[index];
          return DashboardQuickActionChip(
            label: action.$2,
            icon: action.$3,
            color: action.$4,
            onTap: action.$5,
            emphasized: action.$1 == QuickActionType.newLead,
          );
        },
      ),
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
                    ? const Color(0xFF2170E4)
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
              child: Icon(
                icon,
                color: emphasized ? Colors.white : color,
              ),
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
