import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_search_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyRequestsViewAppBar extends StatelessWidget {
  const MyRequestsViewAppBar({
    super.key,
    required this.title,
    this.onHome,
    this.onAvatar,
    required this.onAdd,
  });

  final String title;
  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final VoidCallback onAdd;

  Future<void> _openSearch(BuildContext context) async {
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyRequestsCubit, MyRequestsState>(
      buildWhen: (p, n) =>
          p.filtersOpen != n.filtersOpen ||
          p.filtersActive != n.filtersActive ||
          p.query != n.query,
      builder: (context, state) {
        return HrModuleAppBar(
          onHome: onHome,
          title: title,
          onAvatar: onAvatar,
          onSearch: () => _openSearch(context),
          searchActive: state.query.trim().isNotEmpty,
          onFilter: () => context.read<MyRequestsCubit>().toggleFilters(),
          filterActive: state.filtersOpen || state.filtersActive,
          onAdd: onAdd,
        );
      },
    );
  }
}
