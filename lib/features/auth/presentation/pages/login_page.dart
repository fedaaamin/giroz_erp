import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/auth/domain/failures/auth_failure.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/auth/presentation/widgets/erp_logo.dart';
import 'package:giroz_erp/features/auth/presentation/widgets/login_background.dart';
import 'package:giroz_erp/features/auth/presentation/widgets/login_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          final l10n = AppLocalizations.of(context);
          final message = switch (state.code) {
            AuthFailureCode.emptyFields => l10n.authFieldsRequired,
            AuthFailureCode.invalidCredentials => l10n.authInvalidCredentials,
            AuthFailureCode.network => l10n.authNetworkError,
            AuthFailureCode.unknown => l10n.errorGeneric,
          };
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final onSurface = isDark ? scheme.onSurface : AppColors.onSurface;
    final cardBorder = isDark
        ? scheme.outlineVariant.withValues(alpha: 0.45)
        : Colors.white.withValues(alpha: 0.65);
    final cardColor = isDark
        ? scheme.surfaceContainerHigh.withValues(alpha: 0.88)
        : Colors.white.withValues(alpha: 0.82);

    return LoginBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 384),
              child: Column(
                children: [
                  const ErpLogo(size: 88),
                  const SizedBox(height: 12),
                  Text(
                    l10n.appTitle,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: scheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 28),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.08),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.welcomeBack,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  color: onSurface,
                                ),
                          ),
                          const SizedBox(height: 22),
                          const LoginForm(),
                          const SizedBox(height: 16),
                          Text(
                            l10n.loginDemoAccountsHint,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.35,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
