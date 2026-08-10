import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/settings/domain/favorite_dashboard_type.dart';

class PreferencesState extends Equatable {
  const PreferencesState({
    this.favoriteDashboard = FavoriteDashboardType.sales,
    this.favoriteWidgets = DashboardWidgetType.defaults,
    this.enabledQuickActions = const {
      QuickActionType.newLead,
      QuickActionType.payroll,
      QuickActionType.attendance,
      QuickActionType.more,
    },
  });

  final FavoriteDashboardType favoriteDashboard;
  final List<DashboardWidgetType> favoriteWidgets;
  final Set<QuickActionType> enabledQuickActions;

  PreferencesState copyWith({
    FavoriteDashboardType? favoriteDashboard,
    List<DashboardWidgetType>? favoriteWidgets,
    Set<QuickActionType>? enabledQuickActions,
  }) {
    return PreferencesState(
      favoriteDashboard: favoriteDashboard ?? this.favoriteDashboard,
      favoriteWidgets: favoriteWidgets ?? this.favoriteWidgets,
      enabledQuickActions: enabledQuickActions ?? this.enabledQuickActions,
    );
  }

  @override
  List<Object?> get props => [
        favoriteDashboard,
        favoriteWidgets,
        enabledQuickActions,
      ];
}
