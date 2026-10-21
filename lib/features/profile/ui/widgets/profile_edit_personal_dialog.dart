import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/logic/cubit/profile_cubit.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_dialog_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> showProfileEditPersonalDialog(
  BuildContext context,
  UserProfile profile,
) {
  final cubit = context.read<ProfileCubit>();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: ProfileEditPersonalDialog(profile: profile),
    ),
  );
}

class ProfileEditPersonalDialog extends StatefulWidget {
  const ProfileEditPersonalDialog({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<ProfileEditPersonalDialog> createState() =>
      _ProfileEditPersonalDialogState();
}

class _ProfileEditPersonalDialogState extends State<ProfileEditPersonalDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _addressCtrl = TextEditingController(text: widget.profile.address);
    _phoneCtrl = TextEditingController(text: widget.profile.phoneNumber);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.crmFieldRequired);
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await context.read<ProfileCubit>().updatePersonal(
            name: _nameCtrl.text.trim(),
            address: _addressCtrl.text.trim(),
            phoneNumber: _phoneCtrl.text.trim(),
          );
      if (!mounted) return;
      _closeWithMessage(l10n.profileUpdated);
    } on ApiException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError(l10n.errorGeneric);
    }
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
      title: Text(l10n.personalDetails),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileDialogField(controller: _nameCtrl, label: l10n.profileName),
            const SizedBox(height: 12),
            ProfileDialogField(
              controller: _addressCtrl,
              label: l10n.residentialAddress,
            ),
            const SizedBox(height: 12),
            ProfileDialogField(controller: _phoneCtrl, label: l10n.phone),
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
