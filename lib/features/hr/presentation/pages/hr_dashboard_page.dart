import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

String _hrText(BuildContext context, String en) {
  final isAr = Localizations.localeOf(context).languageCode == 'ar';
  if (!isAr) return en;
  return switch (en) {
    'Last 30 Days' => 'آخر 30 يوم',
    'Last Quarter' => 'الربع الأخير',
    'Year to Date' => 'من بداية السنة',
    'TOTAL EMPLOYEES' => 'إجمالي الموظفين',
    'TOTAL PAYROLL' => 'إجمالي الرواتب',
    'Payrolled by Department' => 'الرواتب حسب القسم',
    'Annualized Salary Breakdown' => 'تفصيل الرواتب السنوي',
    'Employees Attendance Per Department' => 'حضور الموظفين حسب القسم',
    'Monthly Tracking Analysis' => 'تحليل المتابعة الشهرية',
    'Employee Distribution' => 'توزيع الموظفين',
    'List view' => 'عرض قائمة',
    'Pie chart' => 'مخطط دائري',
    'Leave Requests' => 'طلبات الإجازات',
    'Pending & recent leave activity' => 'الطلبات المعلقة والأنشطة الأخيرة',
    'Employee PaySlips Analysis' => 'تحليل قسائم الرواتب',
    'Select PayRoll' => 'اختر فترة الرواتب',
    'Select Department' => 'اختر القسم',
    'Select Employees' => 'اختر الموظف',
    'finance department' => 'قسم المالية',
    'engineering' => 'الهندسة',
    'human resources' => 'الموارد البشرية',
    'Annual' => 'سنوية',
    'Sick' => 'مرضية',
    'Unpaid' => 'غير مدفوعة',
    'Pending' => 'معلق',
    'Approved' => 'معتمد',
    'Finance' => 'المالية',
    'HR' => 'الموارد',
    'Sales' => 'المبيعات',
    'Eng' => 'هندسة',
    '(Attendance)' => '(حضور)',
    '(Absence)' => '(غياب)',
    '(Required)' => '(مطلوب)',
    'DAY 1' => 'اليوم 1',
    'DAY 5' => 'اليوم 5',
    'DAY 10' => 'اليوم 10',
    'DAY 15' => 'اليوم 15',
    'DAY 20' => 'اليوم 20',
    'Engineering' => 'الهندسة',
    'Operations' => 'العمليات',
    'Marketing' => 'التسويق',
    'Customer Support' => 'دعم العملاء',
    'TOTAL' => 'الإجمالي',
    'Eng (42%)' => 'هندسة (42%)',
    'Ops (28%)' => 'العمليات (28%)',
    'Mkt (15%)' => 'التسويق (15%)',
    'Supp (15%)' => 'الدعم (15%)',
    'JAN' => 'ينا',
    'FEB' => 'فبر',
    'MAR' => 'مار',
    'APR' => 'أبر',
    'Gross Salary' => 'الراتب الإجمالي',
    'Net Salary' => 'صافي الراتب',
    'Bonuses' => 'المكافآت',
    _ => en,
  };
}

/// Same HR dashboard chart/metric cards used on Favorite Dashboard.
class HrDashboardFavoriteCard extends StatelessWidget {
  const HrDashboardFavoriteCard({super.key, required this.type});

  final DashboardWidgetType type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return switch (type) {
      DashboardWidgetType.totalEmployees => _MetricCard(
          icon: Icons.groups_outlined,
          title: _hrText(context, 'TOTAL EMPLOYEES'),
          value: '1,284',
          badge: '+4%',
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.totalEmployees,
        ),
      DashboardWidgetType.payrollSummary => _MetricCard(
          icon: Icons.payments_outlined,
          title: _hrText(context, 'TOTAL PAYROLL'),
          value: '\$4.2M',
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollSummary,
        ),
      DashboardWidgetType.payrollByDepartment => _SectionCard(
          title: _hrText(context, 'Payrolled by Department'),
          subtitle: _hrText(context, 'Annualized Salary Breakdown'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollByDepartment,
          child: const _PayrollBars(),
        ),
      DashboardWidgetType.attendanceGauge => _SectionCard(
          title: _hrText(context, 'Employees Attendance Per Department'),
          subtitle: _hrText(context, 'Monthly Tracking Analysis'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.attendanceGauge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AttendanceLegend(scheme: scheme),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: _AttendanceChart(scheme: scheme),
              ),
            ],
          ),
        ),
      DashboardWidgetType.employeeDistribution => _FavoriteDistributionCard(
          isDark: isDark,
          scheme: scheme,
        ),
      DashboardWidgetType.leaveRequests => _SectionCard(
          title: _hrText(context, 'Leave Requests'),
          subtitle: _hrText(context, 'Pending & recent leave activity'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.leaveRequests,
          child: const _LeaveRequestsPreview(),
        ),
      DashboardWidgetType.payslipAnalysis => _SectionCard(
          title: _hrText(context, 'Employee PaySlips Analysis'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payslipAnalysis,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 220,
                child: _PayslipBars(scheme: scheme),
              ),
              const SizedBox(height: 12),
              _PayslipLegend(scheme: scheme),
            ],
          ),
        ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _FavoriteDistributionCard extends StatefulWidget {
  const _FavoriteDistributionCard({
    required this.isDark,
    required this.scheme,
  });

  final bool isDark;
  final ColorScheme scheme;

  @override
  State<_FavoriteDistributionCard> createState() =>
      _FavoriteDistributionCardState();
}

class _FavoriteDistributionCardState extends State<_FavoriteDistributionCard> {
  bool _showPie = false;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: _hrText(context, 'Employee Distribution'),
      isDark: widget.isDark,
      scheme: widget.scheme,
      favoriteType: DashboardWidgetType.employeeDistribution,
      action: IconButton(
        tooltip: _showPie
            ? _hrText(context, 'List view')
            : _hrText(context, 'Pie chart'),
        onPressed: () => setState(() => _showPie = !_showPie),
        icon: Icon(
          _showPie
              ? Icons.list_alt_rounded
              : Icons.pie_chart_outline_rounded,
          color: widget.scheme.onSurfaceVariant,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: _showPie
            ? _DistributionPie(
                key: const ValueKey('pie'),
                scheme: widget.scheme,
              )
            : _DistributionList(
                key: const ValueKey('list'),
                scheme: widget.scheme,
              ),
      ),
    );
  }
}

/// HR Connect dashboard body — app theme cards + interactive filters.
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
      builder: (ctx) => _HrFilterSheet(
        title: l10n.filterOptions,
        label: l10n.dateRangeType,
        value: _dateRange,
        options: [
          _hrText(context, 'Last 30 Days'),
          _hrText(context, 'Last Quarter'),
          _hrText(context, 'Year to Date'),
        ],
        applyLabel: l10n.apply,
        cancelLabel: l10n.close,
      ),
    );
    if (result != null && mounted) setState(() => _dateRange = result);
  }

  Future<void> _openPayslipFilter() async {
    final result = await showModalBottomSheet<_PayslipFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => const _PayslipFilterSheet(),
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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.groups_outlined,
                title: _hrText(context, 'TOTAL EMPLOYEES'),
                value: '1,284',
                badge: '+4%',
                isDark: isDark,
                scheme: scheme,
                favoriteType: DashboardWidgetType.totalEmployees,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                icon: Icons.payments_outlined,
                title: _hrText(context, 'TOTAL PAYROLL'),
                value: '\$4.2M',
                isDark: isDark,
                scheme: scheme,
                favoriteType: DashboardWidgetType.payrollSummary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: _hrText(context, 'Payrolled by Department'),
          subtitle: _hrText(context, 'Annualized Salary Breakdown'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollByDepartment,
          action: IconButton(
            tooltip: AppLocalizations.of(context).filterOptions,
            onPressed: _openDateRangeFilter,
            icon: Icon(Icons.tune_rounded, color: scheme.onSurfaceVariant),
          ),
          child: const _PayrollBars(),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: _hrText(context, 'Employees Attendance Per Department'),
          subtitle: _hrText(context, 'Monthly Tracking Analysis'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.attendanceGauge,
          action: IconButton(
            tooltip: AppLocalizations.of(context).filter,
            onPressed: _openPayslipFilter,
            icon: Icon(Icons.filter_list_rounded, color: scheme.onSurfaceVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AttendanceLegend(scheme: scheme),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: _AttendanceChart(scheme: scheme),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: _hrText(context, 'Employee Distribution'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.employeeDistribution,
          action: IconButton(
            tooltip: _showPieDistribution
                ? _hrText(context, 'List view')
                : _hrText(context, 'Pie chart'),
            onPressed: () =>
                setState(() => _showPieDistribution = !_showPieDistribution),
            icon: Icon(
              _showPieDistribution
                  ? Icons.list_alt_rounded
                  : Icons.pie_chart_outline_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: _showPieDistribution
                ? _DistributionPie(key: const ValueKey('pie'), scheme: scheme)
                : _DistributionList(
                    key: const ValueKey('list'),
                    scheme: scheme,
                  ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: _hrText(context, 'Leave Requests'),
          subtitle: _hrText(context, 'Pending & recent leave activity'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.leaveRequests,
          child: const _LeaveRequestsPreview(),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: _hrText(context, 'Employee PaySlips Analysis'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payslipAnalysis,
          action: IconButton(
            tooltip: AppLocalizations.of(context).filter,
            onPressed: _openPayslipFilter,
            icon: Icon(Icons.filter_list_rounded, color: scheme.onSurfaceVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: _openPayslipFilter,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.person,
                          size: 16,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            _selectedEmployee.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: _PayslipBars(scheme: scheme),
              ),
              const SizedBox(height: 12),
              _PayslipLegend(scheme: scheme),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Sheets ─────────────────────────────────────────────────────────────────

Future<bool> showHrSearchFilterModal(BuildContext context) async {
  final result = await showModalBottomSheet<_PayslipFilterResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => const _SearchFilterSheet(),
  );
  return result != null;
}

class _HrFilterSheet extends StatefulWidget {
  const _HrFilterSheet({
    required this.title,
    required this.label,
    required this.value,
    required this.options,
    required this.applyLabel,
    required this.cancelLabel,
  });

  final String title;
  final String label;
  final String value;
  final List<String> options;
  final String applyLabel;
  final String cancelLabel;

  @override
  State<_HrFilterSheet> createState() => _HrFilterSheetState();
}

class _HrFilterSheetState extends State<_HrFilterSheet> {
  late String _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : Colors.white;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _value,
                decoration: _fieldDeco(scheme, isDark),
                items: widget.options
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _value = v);
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark
                              ? scheme.surfaceContainerHigh
                              : const Color(0xFFF4F6F9),
                          foregroundColor: scheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(widget.cancelLabel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, _value),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(widget.applyLabel),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _PayslipFilterResult {
  const _PayslipFilterResult({this.payroll, this.department, this.employee});
  final String? payroll;
  final String? department;
  final String? employee;
}

class _PayslipFilterSheet extends StatefulWidget {
  const _PayslipFilterSheet();

  @override
  State<_PayslipFilterSheet> createState() => _PayslipFilterSheetState();
}

class _PayslipFilterSheetState extends State<_PayslipFilterSheet> {
  String? _payroll = '08-July_14-July_2026';
  String? _department = 'finance department';
  String? _employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : Colors.white;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.filterOptions,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _label(context, _hrText(context, 'Select PayRoll')),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _payroll,
                decoration: _fieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: '08-July_14-July_2026',
                    child: Text(
                      '08-July_14-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: '01-July_07-July_2026',
                    child: Text(
                      '01-July_07-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _payroll = v),
              ),
              const SizedBox(height: 12),
              _label(context, _hrText(context, 'Select Department')),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _department,
                decoration: _fieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: 'finance department',
                    child: Text(_hrText(context, 'finance department')),
                  ),
                  DropdownMenuItem(
                    value: 'engineering',
                    child: Text(_hrText(context, 'engineering')),
                  ),
                  DropdownMenuItem(
                    value: 'human resources',
                    child: Text(_hrText(context, 'human resources')),
                  ),
                ],
                onChanged: (v) => setState(() => _department = v),
              ),
              const SizedBox(height: 12),
              _label(context, _hrText(context, 'Select Employees')),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _employee,
                decoration: _fieldDeco(scheme, isDark),
                hint: Text(l10n.pleaseSelect),
                items: [
                  DropdownMenuItem(
                    value: 'Elena Rodriguez',
                    child: Text('Elena Rodriguez'),
                  ),
                  DropdownMenuItem(value: 'John Doe', child: Text('John Doe')),
                  DropdownMenuItem(
                    value: 'Jane Smith',
                    child: Text('Jane Smith'),
                  ),
                ],
                onChanged: (v) => setState(() => _employee = v),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () {
                          setState(() {
                            _payroll = '08-July_14-July_2026';
                            _department = 'finance department';
                            _employee = null;
                          });
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark
                              ? scheme.surfaceContainerHigh
                              : const Color(0xFFF4F6F9),
                          foregroundColor: scheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.reset),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          _PayslipFilterResult(
                            payroll: _payroll,
                            department: _department,
                            employee: _employee,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.apply),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );
}

class _SearchFilterSheet extends StatefulWidget {
  const _SearchFilterSheet();

  @override
  State<_SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<_SearchFilterSheet> {
  String? _payroll = '08-July_14-July_2026';
  String? _department = 'finance department';
  String? _employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : Colors.white;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.advancedSearch,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _hrText(context, 'Select PayRoll'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _payroll,
                decoration: _fieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: '08-July_14-July_2026',
                    child: Text(
                      '08-July_14-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: '01-July_07-July_2026',
                    child: Text(
                      '01-July_07-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _payroll = v),
              ),
              const SizedBox(height: 12),
              Text(
                _hrText(context, 'Select Department'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _department,
                decoration: _fieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: 'finance department',
                    child: Text(_hrText(context, 'finance department')),
                  ),
                  DropdownMenuItem(
                    value: 'engineering',
                    child: Text(_hrText(context, 'engineering')),
                  ),
                  DropdownMenuItem(
                    value: 'human resources',
                    child: Text(_hrText(context, 'human resources')),
                  ),
                ],
                onChanged: (v) => setState(() => _department = v),
              ),
              const SizedBox(height: 12),
              Text(
                _hrText(context, 'Select Employees'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _employee,
                decoration: _fieldDeco(scheme, isDark),
                hint: Text(l10n.pleaseSelect),
                items: [
                  DropdownMenuItem(value: 'John Doe', child: Text('John Doe')),
                  DropdownMenuItem(
                    value: 'Jane Smith',
                    child: Text('Jane Smith'),
                  ),
                  DropdownMenuItem(
                    value: 'Elena Rodriguez',
                    child: Text('Elena Rodriguez'),
                  ),
                ],
                onChanged: (v) => setState(() => _employee = v),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark
                              ? scheme.surfaceContainerHigh
                              : const Color(0xFFF4F6F9),
                          foregroundColor: scheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.cancel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          _PayslipFilterResult(
                            payroll: _payroll,
                            department: _department,
                            employee: _employee,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.search),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 4),
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDeco(ColorScheme scheme, bool isDark) => InputDecoration(
      filled: true,
      fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );

// ─── Cards / charts ─────────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.isDark,
    required this.scheme,
    this.badge,
    this.favoriteType,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? badge;
  final bool isDark;
  final ColorScheme scheme;
  final DashboardWidgetType? favoriteType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      decoration: BoxDecoration(
        gradient: AppColors.softCardGradient(
          AppColors.secondary,
          dark: isDark,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.secondary.withValues(alpha: 0.12),
                    ),
                    child: Icon(icon, size: 18, color: AppColors.secondary),
                  ),
                  const Spacer(),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.trending_up_rounded,
                            size: 12,
                            color: Color(0xFF16A34A),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            badge!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24,
                  height: 1.1,
                  letterSpacing: -0.4,
                  fontWeight: FontWeight.w800,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ],
          ),
          if (favoriteType != null)
            Positioned(
              top: -2,
              right: -2,
              child: WidgetFavoriteButton(type: favoriteType!, size: 18),
            ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    required this.isDark,
    required this.scheme,
    this.subtitle,
    this.action,
    this.favoriteType,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? action;
  final bool isDark;
  final ColorScheme scheme;
  final DashboardWidgetType? favoriteType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 18),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.07),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 2, top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 16,
                            letterSpacing: -0.2,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (favoriteType != null)
                WidgetFavoriteButton(type: favoriteType!, size: 18),
              ?action,
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _LeaveRequestsPreview extends StatelessWidget {
  const _LeaveRequestsPreview();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = const [
      ('Elena Rodriguez', 'Annual', 'Pending'),
      ('Michael Chen', 'Sick', 'Approved'),
      ('Sara Ahmed', 'Unpaid', 'Pending'),
    ];

    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.$1,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  _hrText(context, item.$2),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.$3 == 'Pending'
                        ? AppColors.accentAmber.withValues(alpha: 0.15)
                        : AppColors.accentGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    _hrText(context, item.$3),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.$3 == 'Pending'
                          ? AppColors.accentAmber
                          : AppColors.accentGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PayrollBars extends StatelessWidget {
  const _PayrollBars();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const labels = ['Finance', 'HR', 'Sales', 'Eng'];
    const tips = ['\$75k', '\$185k', '\$120k', '\$145k'];
    const heights = [0.35, 0.85, 0.55, 0.65];
    const colors = [
      AppColors.danger,
      AppColors.onSurface,
      AppColors.accentAmber,
      AppColors.secondary,
    ];

    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(labels.length, (i) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Tooltip(
                        message: tips[i],
                        child: FractionallySizedBox(
                          heightFactor: heights[i],
                          widthFactor: 0.65,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors[i],
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _hrText(context, labels[i]),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _AttendanceLegend extends StatelessWidget {
  const _AttendanceLegend({required this.scheme});
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              t,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        );

    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(AppColors.accentGreen, _hrText(context, '(Attendance)')),
        item(AppColors.danger, _hrText(context, '(Absence)')),
        item(AppColors.secondary, _hrText(context, '(Required)')),
      ],
    );
  }
}

class _AttendanceChart extends StatelessWidget {
  const _AttendanceChart({required this.scheme});
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AttendancePainter(scheme: scheme),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final d in const [
                'DAY 1',
                'DAY 5',
                'DAY 10',
                'DAY 15',
                'DAY 20',
              ])
                Text(
                  _hrText(context, d),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendancePainter extends CustomPainter {
  _AttendancePainter({required this.scheme});
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final chartH = size.height - 22;
    final gridPaint = Paint()
      ..color = scheme.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = chartH * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    void drawLine(List<double> pts, Color color, {bool dashed = false}) {
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final x = size.width * i / (pts.length - 1);
        final y = chartH * pts[i];
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = dashed ? 1.5 : 2.4
          ..style = PaintingStyle.stroke,
      );
      if (!dashed) {
        for (var i = 0; i < pts.length; i++) {
          final x = size.width * i / (pts.length - 1);
          final y = chartH * pts[i];
          canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = color);
        }
      }
    }

    drawLine(const [0.225, 0.225, 0.225, 0.225, 0.225], AppColors.secondary,
        dashed: true);
    drawLine(
        const [0.875, 0.90, 0.80, 0.875, 0.975], AppColors.danger);
    drawLine(
        const [0.325, 0.375, 0.275, 0.375, 0.25], AppColors.accentGreen);
  }

  @override
  bool shouldRepaint(covariant _AttendancePainter oldDelegate) => false;
}

class _DistributionList extends StatelessWidget {
  const _DistributionList({super.key, required this.scheme});
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Engineering', 0.42, '42% (539)'),
      ('Operations', 0.28, '28% (359)'),
      ('Marketing', 0.15, '15% (192)'),
      ('Customer Support', 0.10, '10% (128)'),
    ];
    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _hrText(context, row.$1),
                      style: TextStyle(fontSize: 14, color: scheme.onSurface),
                    ),
                  ),
                  Text(
                    row.$3,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: row.$2,
                  minHeight: 8,
                  color: AppColors.secondary,
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                ),
              ),
            ],
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _DistributionPie extends StatelessWidget {
  const _DistributionPie({super.key, required this.scheme});
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: CustomPaint(
            painter: _PiePainter(),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '1,284',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    _hrText(context, 'TOTAL'),
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.6,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _PieLegend(AppColors.secondary, _hrText(context, 'Eng (42%)'), scheme),
            _PieLegend(
              AppColors.accentAmber,
              _hrText(context, 'Ops (28%)'),
              scheme,
            ),
            _PieLegend(AppColors.onSurface, _hrText(context, 'Mkt (15%)'), scheme),
            _PieLegend(
              AppColors.outlineVariant,
              _hrText(context, 'Supp (15%)'),
              scheme,
            ),
          ],
        ),
      ],
    );
  }
}

class _PieLegend extends StatelessWidget {
  const _PieLegend(this.color, this.label, this.scheme);
  final Color color;
  final String label;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.38;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const slices = [
      (0.42, AppColors.secondary),
      (0.28, AppColors.accentAmber),
      (0.15, AppColors.onSurface),
      (0.15, AppColors.outlineVariant),
    ];
    var start = -90.0 * 3.1415926535 / 180;
    for (final s in slices) {
      final sweep = s.$1 * 2 * 3.1415926535;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = s.$2
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PayslipBars extends StatelessWidget {
  const _PayslipBars({required this.scheme});
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    const groups = [
      [0.60, 0.45, 0.15],
      [0.62, 0.47, 0.10],
      [0.75, 0.55, 0.35],
      [0.58, 0.42, 0.12],
    ];
    const labels = ['JAN', 'FEB', 'MAR', 'APR'];
    const colors = [
      AppColors.danger,
      AppColors.accentGreen,
      AppColors.accentAmber,
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(groups.length, (i) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (j) {
                          final barW = (constraints.maxWidth / 3).clamp(4.0, 10.0);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Container(
                              width: barW,
                              height: constraints.maxHeight * groups[i][j],
                              decoration: BoxDecoration(
                                color: colors[j],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _hrText(context, labels[i]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _PayslipLegend extends StatelessWidget {
  const _PayslipLegend({required this.scheme});
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              t,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        );

    return Wrap(
      spacing: 16,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        item(AppColors.danger, _hrText(context, 'Gross Salary')),
        item(AppColors.accentGreen, _hrText(context, 'Net Salary')),
        item(AppColors.accentAmber, _hrText(context, 'Bonuses')),
      ],
    );
  }
}
