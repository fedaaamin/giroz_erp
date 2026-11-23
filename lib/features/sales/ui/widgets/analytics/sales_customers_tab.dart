import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customers_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/customer/customers_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/design/sales_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesCustomersTab extends StatefulWidget {
  const SalesCustomersTab({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<SalesCustomersTab> createState() => _SalesCustomersTabState();
}

class _SalesCustomersTabState extends State<SalesCustomersTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<CustomersCubit>();
      if (cubit.state.status == ListStatus.initial) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<CustomersCubit, ListViewState<QuotationLookupOption>>(
      builder: (context, state) {
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: widget.onHome,
              title: l10n.customers,
              onAvatar: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
              },
            ),
            const Expanded(child: CustomersPage()),
          ],
        );
      },
    );
  }
}
