import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/dashboard_companies_dialog.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';


class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.name,
    required this.onSettings,
    required this.onNotifications,
    required this.onAvatar,
  });

  final String name;
  final VoidCallback onSettings;
  final VoidCallback onNotifications;
  final VoidCallback onAvatar;

  Future<void> _openCompanies(BuildContext context) async {
    final cubit = context.read<AuthCubit>();
    final auth = cubit.state;
    final companies = auth is AuthSuccess
        ? auth.companies
        : const <CompanyOption>[];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return DashboardCompaniesDialog(
          companies: companies,
          onSelected: (company) async {
            await cubit.selectCompany(company);
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop();
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        InkWell(
          onTap: onAvatar,
          customBorder: const CircleBorder(),
          child: Stack(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: Color(0xFFDCE9FF),
                child: Icon(Icons.person, color: Color(0xFF0058BE)),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF009668),
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.dashboard.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                l10n.hiUser(name),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Companies',
          onPressed: () => _openCompanies(context),
          icon: const Icon(Icons.business_outlined),
        ),
        IconButton(
          tooltip: l10n.settings,
          onPressed: onSettings,
          icon: const Icon(Icons.settings_outlined),
        ),
        IconButton(
          tooltip: l10n.notifications,
          onPressed: onNotifications,
          icon: const Icon(Icons.notifications_outlined),
        ),
      ],
    );
  }
}
