import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/profile/logic/cubit/profile_cubit.dart';
import 'package:giroz_erp/features/profile/logic/cubit/profile_state.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_body.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const _blue = Color(0xFF0058BE);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>()..load(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileAndSecurity),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: ProfilePage._blue.withValues(alpha: 0.12),
              child: const Icon(
                Icons.person,
                size: 18,
                color: ProfilePage._blue,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state.isLoading && state.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = state.profile;
          if (profile == null) {
            return Center(child: Text(state.errorMessage ?? l10n.errorGeneric));
          }
          return ProfileBody(profile: profile);
        },
      ),
    );
  }
}
