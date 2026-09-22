import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/my_requests_view.dart';

class MyRequestsPage extends StatelessWidget {
  const MyRequestsPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final name = auth is AuthSuccess ? auth.user.displayName : '';

    return BlocProvider(
      key: const ValueKey('hr-my-requests-cubit'),
      create: (_) => sl<MyRequestsCubit>()..bootstrap(),
      child: MyRequestsView(
        employeeName: name,
        onHome: onHome,
        onAvatar: onAvatar,
      ),
    );
  }
}
