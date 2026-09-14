import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/auth/presentation/widgets/custom_auth_text_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _companyIdController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _companyIdController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().login(
          identifier: _identifierController.text,
          password: _passwordController.text,
          companyId: _companyIdController.text.trim().isEmpty
              ? 'GIROZ'
              : _companyIdController.text,
          rememberMe: _rememberMe,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLoading = context.watch<AuthCubit>().state is AuthLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomAuthTextField(
          label: l10n.emailOrUsername,
          hintText: l10n.emailOrUsernameHint,
          prefixIcon: Icons.alternate_email,
          controller: _identifierController,
          enabled: !isLoading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        CustomAuthTextField(
          label: l10n.password,
          hintText: l10n.passwordHint,
          prefixIcon: Icons.lock_outline,
          controller: _passwordController,
          enabled: !isLoading,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.next,
          suffix: IconButton(
            onPressed: isLoading
                ? null
                : () => setState(() => _obscurePassword = !_obscurePassword),
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CustomAuthTextField(
          label: l10n.companyId,
          hintText: '${l10n.companyIdHint} (optional)',
          prefixIcon: Icons.domain,
          controller: _companyIdController,
          enabled: !isLoading,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (!isLoading) _submit();
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: _rememberMe,
                activeColor: AppColors.secondary,
                onChanged: isLoading
                    ? null
                    : (value) => setState(() => _rememberMe = value ?? false),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: isLoading
                    ? null
                    : () => setState(() => _rememberMe = !_rememberMe),
                child: Text(
                  l10n.rememberMe,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.forgotPasswordComingSoon)),
                      );
                    },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.secondary,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  letterSpacing: 0.05 * 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(l10n.forgotPassword),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: isLoading ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              disabledBackgroundColor:
                  AppColors.secondary.withValues(alpha: 0.7),
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.signIn,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 17 / 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.login, size: 22),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
