import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/quotation/quotations_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/design/sales_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesQuotationsTab extends StatefulWidget {
  const SalesQuotationsTab({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<SalesQuotationsTab> createState() => _SalesQuotationsTabState();
}

class _SalesQuotationsTabState extends State<SalesQuotationsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<QuotationsCubit>();
      if (cubit.state.status == ListStatus.initial) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<QuotationsCubit, ListViewState<Quotation>>(
      builder: (context, quotesState) {
        final cubit = context.read<QuotationsCubit>();
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: widget.onHome,
              title: l10n.quotations,
              searchActive: cubit.filtersActive,
              onSearch: () => QuotationsPage.openSearch(context),
              onAvatar: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
              },
            ),
            const Expanded(child: QuotationsPage()),
          ],
        );
      },
    );
  }
}
