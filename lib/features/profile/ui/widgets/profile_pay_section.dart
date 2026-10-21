import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_row.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_section.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_theme_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfilePaySection extends StatelessWidget {
  const ProfilePaySection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProfileDetailSection(
      title: l10n.salaryDetails,
      rows: [
        _row(Icons.payments_outlined, l10n.basicSalary, profileMoney(profile.basicSalary)),
        _row(Icons.account_balance_wallet_outlined, l10n.grossSalary, profileMoney(profile.grossSalary)),
        _row(Icons.savings_outlined, l10n.netSalary, profileMoney(profile.netSalary)),
        _row(Icons.pin_outlined, l10n.accountNumber, profileText(profile.accountNumber)),
        _row(Icons.account_balance_outlined, l10n.bankName, profileText(profile.bankName)),
        _row(Icons.health_and_safety_outlined, l10n.sociallyInsured, profileFlag(profile.isSociallyInsured, l10n)),
        _row(Icons.receipt_long_outlined, l10n.applyTaxes, profileFlag(profile.applyTaxes, l10n)),
      ],
    );
  }

  ProfileDetailRow _row(IconData icon, String label, String value) {
    return ProfileDetailRow(
      icon: icon,
      iconBg: profileTeal.withValues(alpha: 0.12),
      iconColor: profileTeal,
      label: label,
      value: value,
    );
  }
}
