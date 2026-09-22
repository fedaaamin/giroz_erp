import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_state.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyRequestsCubit, MyRequestsState>(
      buildWhen: (p, n) =>
          p.filtersOpen != n.filtersOpen || p.filtersActive != n.filtersActive,
      builder: (context, state) {
        return HrModuleAppBar(
          onHome: onHome,
          title: title,
          onAvatar: onAvatar,
          onFilter: () => context.read<MyRequestsCubit>().toggleFilters(),
          filterActive: state.filtersOpen || state.filtersActive,
          onAdd: onAdd,
        );
      },
    );
  }
}
