import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/features/settings/data/models/favorite_dashboard_type.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _clearedFavoriteWidgets = '__none__';

class PreferencesCubit extends Cubit<PreferencesState> {
  PreferencesCubit(this._prefs) : super(const PreferencesState()) {
    _hydrate();
  }

  final SharedPreferences _prefs;

  void _hydrate() {
    final favoriteRaw = _prefs.getString(
      AppConstants.prefsFavoriteDashboardKey,
    );
    final widgetsRaw = _prefs.getStringList(
      AppConstants.prefsFavoriteWidgetsKey,
    );
    final actionsRaw = _prefs.getStringList(AppConstants.prefsQuickActionsKey);

    final favorite = FavoriteDashboardType.values.firstWhere(
      (e) => e.name == favoriteRaw,
      orElse: () => FavoriteDashboardType.sales,
    );

    final widgets = _readFavoriteWidgets(widgetsRaw);

    final actions = actionsRaw == null
        ? QuickActionType.defaults
        : actionsRaw
              .map(QuickActionType.fromPersistedName)
              .whereType<QuickActionType>()
              .toSet()
              .take(QuickActionType.maxFavorites)
              .toList(growable: false);

    final enabledQuickActions = actions.isEmpty
        ? QuickActionType.defaults
        : actions;

    emit(
      state.copyWith(
        favoriteDashboard: favorite,
        favoriteWidgets: widgets,
        enabledQuickActions: enabledQuickActions,
      ),
    );

    if (widgetsRaw != null &&
        widgetsRaw.length > DashboardWidgetType.maxFavorites) {
      _prefs.setStringList(
        AppConstants.prefsFavoriteWidgetsKey,
        _storedFavoriteWidgetNames(widgets),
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
    await _persistFavoriteWidgets(unique);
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
    await _persistFavoriteWidgets(next);
    return true;
  }

  /// `null` means the user never picked charts. An empty list means they cleared them.
  List<DashboardWidgetType> _readFavoriteWidgets(List<String>? raw) {
    if (raw == null) return DashboardWidgetType.defaults;
    return raw
        .where((name) => name != _clearedFavoriteWidgets)
        .map(DashboardWidgetType.fromPersistedName)
        .whereType<DashboardWidgetType>()
        .take(DashboardWidgetType.maxFavorites)
        .toList(growable: false);
  }

  Future<void> _persistFavoriteWidgets(List<DashboardWidgetType> widgets) {
    return _prefs.setStringList(
      AppConstants.prefsFavoriteWidgetsKey,
      _storedFavoriteWidgetNames(widgets),
    );
  }

  /// Android drops an empty string list, so a cleared dashboard is stored as a marker.
  List<String> _storedFavoriteWidgetNames(List<DashboardWidgetType> widgets) {
    if (widgets.isEmpty) return const [_clearedFavoriteWidgets];
    return widgets.map((widget) => widget.name).toList(growable: false);
  }

  Future<void> setQuickActions(List<QuickActionType> actions) async {
    final unique = <QuickActionType>[];
    for (final action in actions) {
      if (!unique.contains(action)) unique.add(action);
      if (unique.length >= QuickActionType.maxFavorites) break;
    }
    emit(state.copyWith(enabledQuickActions: unique));
    await _prefs.setStringList(
      AppConstants.prefsQuickActionsKey,
      unique.map((e) => e.name).toList(growable: false),
    );
  }

  Future<void> toggleQuickAction(QuickActionType action) async {
    final next = List<QuickActionType>.from(state.enabledQuickActions);
    if (next.contains(action)) {
      next.remove(action);
    } else {
      if (next.length >= QuickActionType.maxFavorites) return;
      next.add(action);
    }
    await setQuickActions(next);
  }
}
