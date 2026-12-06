import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/delivery/deliveries_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/design/sales_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesDeliveriesTab extends StatefulWidget {
  const SalesDeliveriesTab({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<SalesDeliveriesTab> createState() => _SalesDeliveriesTabState();
}

class _SalesDeliveriesTabState extends State<SalesDeliveriesTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<DeliveriesCubit>();
      if (cubit.state.status == ListStatus.initial) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<DeliveriesCubit, ListViewState<Delivery>>(
      builder: (context, _) {
        final cubit = context.read<DeliveriesCubit>();
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: widget.onHome,
              title: l10n.deliveries,
              searchActive: cubit.filtersActive,
              onSearch: () => DeliveriesPage.openSearch(context),
              onAvatar: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
              },
            ),
            const Expanded(child: DeliveriesPage()),
          ],
        );
      },
    );
  }
}
