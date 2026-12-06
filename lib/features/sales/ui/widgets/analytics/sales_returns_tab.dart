import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/return/returns_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/design/sales_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesReturnsTab extends StatefulWidget {
  const SalesReturnsTab({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<SalesReturnsTab> createState() => _SalesReturnsTabState();
}

class _SalesReturnsTabState extends State<SalesReturnsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<ReturnsCubit>();
      if (cubit.state.status == ListStatus.initial) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ReturnsCubit, ListViewState<SalesReturn>>(
      builder: (context, _) {
        final cubit = context.read<ReturnsCubit>();
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: widget.onHome,
              title: l10n.returns,
              searchActive: cubit.filtersActive,
              onSearch: () => ReturnsPage.openSearch(context),
              onAvatar: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
              },
            ),
            const Expanded(child: ReturnsPage()),
          ],
        );
      },
    );
  }
}
