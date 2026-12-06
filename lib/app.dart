import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:giroz_erp/core/constants/app_assets.dart';
import 'package:giroz_erp/features/settings/logic/cubit/app_settings_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/app_settings_state.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/themes/app_theme.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/auth/ui/screens/login_page.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/claims/ui/claims_session_listener.dart';
import 'package:giroz_erp/features/home/ui/screens/home_shell_page.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/time_tracking/task_tracking_floating_bar.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class GirozErpApp extends StatelessWidget {
  const GirozErpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AppSettingsCubit>()),
        BlocProvider.value(value: sl<PreferencesCubit>()),
        BlocProvider.value(value: sl<AuthCubit>()),
        BlocProvider.value(value: sl<ClaimsCubit>()),
        BlocProvider.value(value: sl<CompanyConfigCubit>()),
      ],
      child: ClaimsSessionListener(
        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, settings) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Giroz ERP',
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: settings.themeMode,
              locale: settings.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              builder: (context, child) {
                return Directionality(
                  textDirection: settings.isRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: Stack(
                    children: [
                      child ?? const SizedBox.shrink(),
                      const TaskTrackingFloatingBar(),
                    ],
                  ),
                );
              },
              home: BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (prev, next) {
                  if (prev.runtimeType != next.runtimeType) return true;
                  if (prev is AuthSuccess && next is AuthSuccess) {
                    return prev.user != next.user;
                  }
                  return false;
                },
                builder: (context, authState) {
                  final Widget child;
                  final String key;
                  if (authState is AuthRestoring) {
                    child = const _SessionRestoreView();
                    key = 'auth-restoring';
                  } else if (authState is AuthSuccess) {
                    child = const HomeShellPage();
                    key = 'auth-in';
                  } else {
                    child = const LoginPage();
                    key = 'auth-out';
                  }
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    reverseDuration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (page, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.03),
                            end: Offset.zero,
                          ).animate(animation),
                          child: page,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<String>(key),
                      child: child,
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SessionRestoreView extends StatelessWidget {
  const _SessionRestoreView();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bg = AppColors.logoBackground(brightness);
    final indicatorColor = brightness == Brightness.dark
        ? Colors.white70
        : AppColors.secondary;

    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.logoForBrightness(brightness),
              width: 160,
              height: 160,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: indicatorColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
