import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_filter_sheet.dart';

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
      buildWhen: (p, n) => p.filtersActive != n.filtersActive,
      builder: (context, state) {
        return HrModuleAppBar(
          onHome: onHome,
          title: title,
          onAvatar: onAvatar,
          onFilter: () => openMyRequestsFilterSheet(context),
          filterActive: state.filtersActive,
          onAdd: onAdd,
        );
      },
    );
  }
}
