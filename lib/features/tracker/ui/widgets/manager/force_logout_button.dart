import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Confirms then force-logs out a salesman from the supervisor device.
class ForceLogoutButton extends StatelessWidget {
  const ForceLogoutButton({super.key, required this.userId});

  final String userId;

  Future<void> _confirmAndLogout(BuildContext context) async {
    final l10n = TrackerL10n.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.forceLogoutSalesman),
        content: Text(l10n.forceLogoutSubtitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.forceLogoutSalesman),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await context.read<TrackerTeamCubit>().forceLogoutUser(userId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.forceLogoutDone
              : (context.read<TrackerTeamCubit>().state.errorMessage ??
                    l10n.forceLogoutSalesman),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: TrackerL10n.of(context).forceLogoutSalesman,
      onPressed: () => _confirmAndLogout(context),
      icon: const Icon(Icons.logout_rounded),
    );
  }
}
