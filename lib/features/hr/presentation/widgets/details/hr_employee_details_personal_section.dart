import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_detail_field.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_details_section_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrEmployeeDetailsPersonalSection extends StatelessWidget {
  const HrEmployeeDetailsPersonalSection({
    super.key,
    required this.employee,
    required this.address,
    required this.dob,
    required this.l10n,
    required this.isDark,
    required this.scheme,
    required this.onEditPersonal,
  });

  final Employee employee;
  final String address;
  final DateTime dob;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;
  final VoidCallback onEditPersonal;

  @override
  Widget build(BuildContext context) {
    final dobFmt = DateFormat('MMMM d, yyyy');

    return HrDetailsSectionCard(
      title: l10n.personalDetails,
      isDark: isDark,
      scheme: scheme,
      trailing: TextButton.icon(
        onPressed: onEditPersonal,
        icon: const Icon(Icons.edit_rounded, size: 18),
        label: Text(l10n.edit),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.secondary,
        ),
      ),
      child: Column(
        children: [
          HrDetailField(
            label: l10n.fullName,
            value: employee.name.mock(context),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.emailAddress,
            value: employee.email,
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.phoneNumber,
            value: employee.phone ?? '—',
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.dateOfBirth,
            value: dobFmt.format(dob),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.residentialAddress,
            value: address.mock(context),
            scheme: scheme,
            isLast: true,
          ),
        ],
      ),
    );
  }
}
