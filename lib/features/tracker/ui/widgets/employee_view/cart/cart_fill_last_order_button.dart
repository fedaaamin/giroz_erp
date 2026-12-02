import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Fills the draft cart from the customer's last posted order.
class CartFillLastOrderButton extends StatelessWidget {
  const CartFillLastOrderButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: () => context.read<TrackerSessionCubit>().fillLastOrder(),
        icon: const Icon(Icons.history_rounded, size: 18),
        label: Text(l10n.lastOrderFill),
        style: TextButton.styleFrom(
          foregroundColor: TrackerColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
