import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/profile/logic/cubit/profile_cubit.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_dialog_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> showProfileChangePasswordDialog(BuildContext context) {
  final cubit = context.read<ProfileCubit>();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: const ProfileChangePasswordDialog(),
    ),
  );
}

class ProfileChangePasswordDialog extends StatefulWidget {
  const ProfileChangePasswordDialog({super.key});

  @override
  State<ProfileChangePasswordDialog> createState() =>
      _ProfileChangePasswordDialogState();
}

class _ProfileChangePasswordDialogState
    extends State<ProfileChangePasswordDialog> {
  final _currentCtrl = TextEditingController();
  final _nextCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _nextCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final gap = _validationGap(l10n);
    if (gap != null) {
      setState(() => _error = gap);
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await context.read<ProfileCubit>().changePassword(
            currentPassword: _currentCtrl.text,
            newPassword: _nextCtrl.text,
            confirmPassword: _confirmCtrl.text,
          );
      if (!mounted) return;
      _closeWithMessage(l10n.passwordChanged);
    } on ApiException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError(l10n.errorGeneric);
    }
  }

  String? _validationGap(AppLocalizations l10n) {
    if (_currentCtrl.text.trim().isEmpty ||
        _nextCtrl.text.trim().isEmpty ||
        _confirmCtrl.text.trim().isEmpty) {
      return l10n.crmFieldRequired;
    }
    if (_nextCtrl.text != _confirmCtrl.text) return l10n.passwordsDoNotMatch;
    return null;
  }

  void _closeWithMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.changePassword),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileDialogField(
              controller: _currentCtrl,
              label: l10n.currentPassword,
              obscure: true,
            ),
            const SizedBox(height: 12),
            ProfileDialogField(
              controller: _nextCtrl,
              label: l10n.newPassword,
              obscure: true,
            ),
            const SizedBox(height: 12),
            ProfileDialogField(
              controller: _confirmCtrl,
              label: l10n.confirmPassword,
              obscure: true,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Colors.red.shade700)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
