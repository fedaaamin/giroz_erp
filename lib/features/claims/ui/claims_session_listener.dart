import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';

/// Loads user claims and company modules on auth/company change; clears on logout.
class ClaimsSessionListener extends StatefulWidget {
  const ClaimsSessionListener({super.key, required this.child});

  final Widget child;

  @override
  State<ClaimsSessionListener> createState() => _ClaimsSessionListenerState();
}

class _ClaimsSessionListenerState extends State<ClaimsSessionListener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncClaims(context.read<AuthCubit>().state);
    });
  }

  void _syncClaims(AuthState state) {
    final claimsCubit = context.read<ClaimsCubit>();
    final companyConfig = context.read<CompanyConfigCubit>();
    if (state is AuthSuccess) {
      claimsCubit.load();
      companyConfig.load();
      return;
    }
    if (state is AuthRestoring || state is AuthLoading) return;
    claimsCubit.clear();
    companyConfig.clear();
  }

  bool _shouldSync(AuthState previous, AuthState next) {
    if (next is AuthSuccess) {
      if (previous is! AuthSuccess) return true;
      return previous.companyId != next.companyId ||
          previous.user.id != next.user.id;
    }
    if (previous is AuthSuccess && next is! AuthSuccess) {
      return next is! AuthRestoring && next is! AuthLoading;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: _shouldSync,
      listener: (context, state) => _syncClaims(state),
      child: widget.child,
    );
  }
}
