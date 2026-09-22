import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_payslip_filter_result.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_search_filter_sheet.dart';

export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheet_shell.dart'
    show hrDashboardFieldDeco;
export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_filter_sheet.dart';
export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_payslip_filter_result.dart';
export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_payslip_filter_sheet.dart';
export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_search_filter_sheet.dart';

Future<bool> showHrSearchFilterModal(BuildContext context) async {
  final result = await showModalBottomSheet<HrPayslipFilterResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => const HrSearchFilterSheet(),
  );
  return result != null;
}
