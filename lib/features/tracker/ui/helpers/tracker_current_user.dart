import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';

/// Signed-in user details the tracker screens show (name, id, team).
class TrackerCurrentUser {
  const TrackerCurrentUser({required this.id, required this.displayName});

  final String id;
  final String displayName;

  /// Giroz auth has no team name; kept so ported headers stay unchanged.
  String get teamName => '';

  /// Giroz auth has no per-action permissions; every salesman may do these.
  bool can(String permission) => true;

  String name(bool isAr) => displayName;

  /// Null when nobody is signed in.
  static TrackerCurrentUser? of(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    if (state is! AuthSuccess) return null;
    return TrackerCurrentUser(
      id: state.user.id,
      displayName: state.user.displayName,
    );
  }
}
