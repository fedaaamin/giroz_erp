import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/payroll_detail_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/payroll/hr_payroll_period_widgets.dart';


class HrPayrollPeriodDetailView extends StatelessWidget {
  const HrPayrollPeriodDetailView({super.key});

  static final _money = NumberFormat('#,##0.###');
  static final _date = DateFormat('M/d/yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<PayrollDetailCubit, PayrollDetailState>(
      listenWhen: (p, n) =>
          p.actionMessage != n.actionMessage || p.errorMessage != n.errorMessage,
      listener: (context, state) {
        final msg = state.actionMessage ?? state.errorMessage;
        if (msg == null || msg.isEmpty) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      },
      builder: (context, state) {
        final period = state.period;
        return Scaffold(
          backgroundColor: isDark ? scheme.surface : const Color(0xFFF3F6FB),
          appBar: AppBar(
            backgroundColor: isDark ? scheme.surface : Colors.white,
            elevation: 0,
            title: Text(
              period?.name ?? l10n.payroll,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: isDark ? scheme.onSurface : AppColors.secondary,
              ),
            ),
            actions: [
              if (state.canEdit)
                TextButton(
                  onPressed: state.selectedIds.isEmpty
                      ? null
                      : () => context.read<PayrollDetailCubit>().confirmSelected(),
                  child: Text(l10n.confirmSelected),
                ),
            ],
          ),
          body: state.isLoading && period == null
              ? const Center(child: CircularProgressIndicator())
              : period == null
                  ? Center(child: Text(state.errorMessage ?? l10n.errorGeneric))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      children: [
                        HrPayrollPeriodSummaryCard(
                          period: period,
                          money: _money,
                          dateFmt: _date,
                          canEdit: state.canEdit,
                          l10n: l10n,
                          isDark: isDark,
                          scheme: scheme,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Text(
                              l10n.payroll,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? scheme.onSurface
                                    : AppColors.secondary,
                              ),
                            ),
                            const Spacer(),
                            if (state.canEdit)
                              Text(
                                l10n.editable,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2E7D32),
                                ),
                              )
                            else
                              Text(
                                l10n.readOnly,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        if (state.canEdit) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Checkbox(
                                value: state.selectedIds.length ==
                                        period.lines.length &&
                                    period.lines.isNotEmpty,
                                tristate: true,
                                onChanged: (v) => context
                                    .read<PayrollDetailCubit>()
                                    .toggleSelectAll(v == true),
                              ),
                              Text(l10n.selectAll),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        for (final line in period.lines) ...[
                          HrPayrollEmployeeLineCard(
                            line: line,
                            money: _money,
                            canEdit: state.canEdit,
                            selected: state.selectedIds.contains(line.id),
                            onToggle: () => context
                                .read<PayrollDetailCubit>()
                                .toggleSelect(line.id),
                            onEdit: state.canEdit
                                ? () => _openEdit(context, line)
                                : null,
                            l10n: l10n,
                            isDark: isDark,
                            scheme: scheme,
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
        );
      },
    );
  }

  Future<void> _openEdit(
    BuildContext context,
    PayrollEmployeeLine line,
  ) async {
    final updated = await showModalBottomSheet<PayrollEmployeeLine>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => HrEditLineSheet(line: line),
    );
    if (updated == null || !context.mounted) return;
    await context.read<PayrollDetailCubit>().saveLine(updated);
  }
}
