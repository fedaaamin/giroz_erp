import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/app_settings_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._prefs) : super(const AppSettingsState()) {
    _hydrate();
  }

  final SharedPreferences _prefs;

  void _hydrate() {
    final themeRaw = _prefs.getString(AppConstants.prefsThemeModeKey);
    final localeRaw = _prefs.getString(AppConstants.prefsLocaleKey);

    final themeMode = switch (themeRaw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.system,
    };

    final locale = switch (localeRaw) {
      'ar' => const Locale('ar'),
      _ => const Locale('en'),
    };

    emit(state.copyWith(themeMode: themeMode, locale: locale));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(AppConstants.prefsThemeModeKey, value);
  }

  Future<void> setLocale(Locale locale) async {
    emit(state.copyWith(locale: locale));
    await _prefs.setString(AppConstants.prefsLocaleKey, locale.languageCode);
  }

  Future<void> toggleTheme() async {
    final next = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> toggleLocale() async {
    final next = state.locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    await setLocale(next);
  }
}
