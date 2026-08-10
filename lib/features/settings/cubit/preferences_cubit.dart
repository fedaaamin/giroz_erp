import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/settings/cubit/preferences_state.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/settings/domain/favorite_dashboard_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesCubit extends Cubit<PreferencesState> {
  PreferencesCubit(this._prefs) : super(const PreferencesState()) {
    _hydrate();
  }

  final SharedPreferences _prefs;

  void _hydrate() {
    final favoriteRaw =
        _prefs.getString(AppConstants.prefsFavoriteDashboardKey);
    final widgetsRaw =
        _prefs.getStringList(AppConstants.prefsFavoriteWidgetsKey);
    final actionsRaw =
        _prefs.getStringList(AppConstants.prefsQuickActionsKey);

    final favorite = FavoriteDashboardType.values.firstWhere(
      (e) => e.name == favoriteRaw,
      orElse: () => FavoriteDashboardType.sales,
    );

    final widgets = widgetsRaw == null || widgetsRaw.isEmpty
        ? DashboardWidgetType.defaults
        : widgetsRaw
            .map(DashboardWidgetType.fromPersistedName)
            .whereType<DashboardWidgetType>()
            .take(DashboardWidgetType.maxFavorites)
            .toList(growable: false);

    final actions = actionsRaw == null
        ? state.enabledQuickActions
        : actionsRaw
            .map(
              (name) => QuickActionType.values.firstWhere(
                (e) => e.name == name,
                orElse: () => QuickActionType.more,
              ),
            )
            .toSet();

    final favoriteWidgets =
        widgets.isEmpty ? DashboardWidgetType.defaults : widgets;

    emit(
      state.copyWith(
        favoriteDashboard: favorite,
        favoriteWidgets: favoriteWidgets,
        enabledQuickActions: actions,
      ),
    );

    if (widgetsRaw != null &&
        widgetsRaw.length > DashboardWidgetType.maxFavorites) {
      _prefs.setStringList(
        AppConstants.prefsFavoriteWidgetsKey,
        favoriteWidgets.map((e) => e.name).toList(growable: false),
      );
    }
  }

  Future<void> selectFavoriteDashboard(FavoriteDashboardType type) async {
    emit(state.copyWith(favoriteDashboard: type));
    await _prefs.setString(AppConstants.prefsFavoriteDashboardKey, type.name);
  }

  Future<void> setFavoriteWidgets(List<DashboardWidgetType> widgets) async {
    final unique = <DashboardWidgetType>[];
    for (final widget in widgets) {
      if (!unique.contains(widget)) unique.add(widget);
      if (unique.length >= DashboardWidgetType.maxFavorites) break;
    }
    emit(state.copyWith(favoriteWidgets: unique));
    await _prefs.setStringList(
      AppConstants.prefsFavoriteWidgetsKey,
      unique.map((e) => e.name).toList(growable: false),
    );
  }

  bool isWidgetFavorite(DashboardWidgetType type) =>
      state.favoriteWidgets.contains(type);

  /// Returns `false` when add was blocked because max favorites reached.
  Future<bool> toggleWidgetFavorite(DashboardWidgetType type) async {
    final next = List<DashboardWidgetType>.from(state.favoriteWidgets);
    if (next.contains(type)) {
      next.remove(type);
    } else {
      if (next.length >= DashboardWidgetType.maxFavorites) {
        return false;
      }
      next.add(type);
    }
    emit(state.copyWith(favoriteWidgets: next));
    await _prefs.setStringList(
      AppConstants.prefsFavoriteWidgetsKey,
      next.map((e) => e.name).toList(growable: false),
    );
    return true;
  }

  Future<void> toggleQuickAction(QuickActionType action) async {
    final next = Set<QuickActionType>.from(state.enabledQuickActions);
    if (next.contains(action)) {
      next.remove(action);
    } else {
      next.add(action);
    }
    emit(state.copyWith(enabledQuickActions: next));
    await _prefs.setStringList(
      AppConstants.prefsQuickActionsKey,
      next.map((e) => e.name).toList(growable: false),
    );
  }
}
