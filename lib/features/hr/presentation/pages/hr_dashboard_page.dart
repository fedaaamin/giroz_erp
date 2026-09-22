import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_body.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheets.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_favorite_card.dart';
export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheets.dart'
    show showHrSearchFilterModal;

class HrDashboardPage extends StatefulWidget {
  const HrDashboardPage({super.key});

  @override
  State<HrDashboardPage> createState() => _HrDashboardPageState();
}

class _HrDashboardPageState extends State<HrDashboardPage> {
  bool _showPieDistribution = false;
  String _selectedEmployee = 'Elena Rodriguez';
  String _dateRange = 'Last 30 Days';

  Future<void> _openDateRangeFilter() async {
    final l10n = AppLocalizations.of(context);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => HrFilterSheet(
        title: l10n.filterOptions,
        label: l10n.dateRangeType,
        value: _dateRange,
        options: [
          hrDashboardText(context, 'Last 30 Days'),
          hrDashboardText(context, 'Last Quarter'),
          hrDashboardText(context, 'Year to Date'),
        ],
        applyLabel: l10n.apply,
        cancelLabel: l10n.close,
      ),
    );
    if (result != null && mounted) setState(() => _dateRange = result);
  }

  Future<void> _openPayslipFilter() async {
    final result = await showModalBottomSheet<HrPayslipFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => const HrPayslipFilterSheet(),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result.employee != null && result.employee!.trim().isNotEmpty) {
        _selectedEmployee = result.employee!.trim();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return HrDashboardBody(
      showPieDistribution: _showPieDistribution,
      selectedEmployee: _selectedEmployee,
      onToggleDistribution: () =>
          setState(() => _showPieDistribution = !_showPieDistribution),
      onOpenDateRangeFilter: _openDateRangeFilter,
      onOpenPayslipFilter: _openPayslipFilter,
    );
  }
}
