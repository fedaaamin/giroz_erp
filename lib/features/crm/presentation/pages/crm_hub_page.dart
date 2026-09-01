import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/customers_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/leads_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/opportunities_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/pages/customers_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/leads_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/opportunities_page.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmHubPage extends StatelessWidget {
  const CrmHubPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: onBack == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: onBack,
                ),
          title: Text(l10n.crm),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.leads),
              Tab(text: l10n.customers),
              Tab(text: l10n.opportunities),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocProvider(
              create: (_) => sl<LeadsCubit>()..load(),
              child: const LeadsPage(),
            ),
            BlocProvider(
              create: (_) => sl<CustomersCubit>()..load(),
              child: const CustomersPage(),
            ),
            BlocProvider(
              create: (_) => sl<OpportunitiesCubit>()..load(),
              child: const OpportunitiesPage(),
            ),
          ],
        ),
      ),
    );
  }
}
