import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_state.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Card-level heart toggle bound to [PreferencesCubit].
class WidgetFavoriteButton extends StatelessWidget {
  const WidgetFavoriteButton({
    super.key,
    required this.type,
    this.size = 20,
    this.showSnackBar = true,
    this.inactiveColor,
  });

  final DashboardWidgetType type;
  final double size;
  final bool showSnackBar;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<PreferencesCubit, PreferencesState>(
      buildWhen: (prev, next) => prev.favoriteWidgets != next.favoriteWidgets,
      builder: (context, state) {
        final isFavorite = state.favoriteWidgets.contains(type);
        final tapSize = size + 10;
        return IconButton(
          tooltip: isFavorite
              ? l10n.chartRemovedFromHome
              : l10n.chartAddedToHome,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(width: tapSize, height: tapSize),
          style: IconButton.styleFrom(
            minimumSize: Size(tapSize, tapSize),
            maximumSize: Size(tapSize, tapSize),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
          onPressed: () async {
            final messenger = ScaffoldMessenger.maybeOf(context);
            final cubit = context.read<PreferencesCubit>();
            final wasFavorite = cubit.isWidgetFavorite(type);
            final ok = await cubit.toggleWidgetFavorite(type);
            if (!showSnackBar || messenger == null) return;
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    !ok
                        ? l10n.favoriteWidgetsMax(
                            DashboardWidgetType.maxFavorites,
                          )
                        : wasFavorite
                        ? l10n.chartRemovedFromHome
                        : l10n.chartAddedToHome,
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
          },
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            size: size,
            color: isFavorite
                ? const Color(0xFFE11D48)
                : inactiveColor ??
                      Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}
