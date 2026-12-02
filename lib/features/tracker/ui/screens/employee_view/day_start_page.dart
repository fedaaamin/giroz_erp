import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/settlement_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/attendance_button.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/day_home_hint.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/day_home_progress.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/inventory_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/totals_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class DayStartPage extends StatefulWidget {
  const DayStartPage({super.key});

  @override
  State<DayStartPage> createState() => _DayStartPageState();
}

class _DayStartPageState extends State<DayStartPage> {
  final _lineOk = <String>{};
  final _qty = <String, TextEditingController>{};
  bool _loading = false;
  bool _bound = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final master = context.read<TrackerSessionCubit>().state.master;
      if (master != null) setState(() => _bindLines(master));
    });
  }

  @override
  void dispose() {
    for (final c in _qty.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _bindLines(MasterData master) {
    if (_bound) return;
    for (final line in master.load.lines) {
      _qty[line.productId] = TextEditingController(
        text: AppFormat.qty(line.qtyExpected),
      );
      if (master.load.confirmed) _lineOk.add(line.productId);
    }
    _bound = true;
  }

  /// Runs a cubit action with a local spinner. Failures reach the hub dialog.
  Future<void> _run(
    Future<void> Function() action, {
    VoidCallback? onOk,
  }) async {
    setState(() => _loading = true);
    await action();
    if (!mounted) return;
    setState(() => _loading = false);
    final hasError = context.read<TrackerSessionCubit>().state.error != null;
    if (!hasError) onOk?.call();
  }

  List<LoadLine> _linesFrom(MasterData master) {
    return [
      for (final line in master.load.lines)
        line.copyWith(
          qtyConfirmed:
              double.tryParse(_qty[line.productId]?.text ?? '') ??
              line.qtyExpected,
        ),
    ];
  }

  Future<void> _toggleLine(MasterData master, String productId) async {
    if (master.load.confirmed) return;
    if (_lineOk.contains(productId)) {
      setState(() => _lineOk.remove(productId));
      return;
    }
    final expected = master.load.lines
        .firstWhere((l) => l.productId == productId)
        .qtyExpected;
    final actual = double.tryParse(_qty[productId]?.text ?? '') ?? -1;
    if ((actual - expected).abs() > 0.001) {
      if (mounted) context.showError(TrackerL10n.of(context).qtyMustMatch);
      return;
    }
    setState(() => _lineOk.add(productId));
  }

  void _toggleSelectAll(MasterData master) {
    if (master.load.confirmed) return;
    final allSelected =
        master.load.lines.isNotEmpty &&
        _lineOk.length == master.load.lines.length;
    if (allSelected) {
      setState(() => _lineOk.clear());
      return;
    }
    // Match expected qty then check every line.
    for (final line in master.load.lines) {
      _qty[line.productId]?.text = AppFormat.qty(line.qtyExpected);
    }
    setState(() {
      _lineOk
        ..clear()
        ..addAll(master.load.lines.map((l) => l.productId));
    });
  }

  Future<void> _confirmStock(MasterData master) async {
    if (master.load.confirmed) return;
    if (_lineOk.length != master.load.lines.length) {
      if (mounted) context.showError(TrackerL10n.of(context).mustConfirmStock);
      return;
    }
    for (final line in master.load.lines) {
      final actual = double.tryParse(_qty[line.productId]?.text ?? '') ?? -1;
      if ((actual - line.qtyExpected).abs() > 0.001) {
        if (mounted) context.showError(TrackerL10n.of(context).qtyMustMatch);
        return;
      }
    }
    await _run(
      () => context.read<TrackerSessionCubit>().confirmLoad(_linesFrom(master)),
    );
  }

  Future<void> _endDay() async {
    final l10n = TrackerL10n.of(context);
    final shift = context.read<TrackerSessionCubit>().state.shift;
    if (shift == null) return;
    if (!shift.settled) {
      if (!mounted) return;
      context.showError(l10n.mustCollectFirst);
      await TrackerNavigator.push(
        context,
        const SettlementPage(endDayAfter: true),
      );
      return;
    }
    if (shift.cashierConfirmed) {
      if (mounted) context.showOk(l10n.dayClosed);
      return;
    }
    await _run(
      () => context.read<TrackerSessionCubit>().confirmCashier(),
      onOk: () {
        if (mounted) context.showOk(l10n.dayClosed);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final isAr = l10n.isAr;
    final master = session.master;
    final shift = session.shift;
    if (master != null) _bindLines(master);

    final attendanceDone = shift?.attendanceDone == true;
    final loadDone = master?.load.confirmed == true;

    if (master == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        DayHomeProgress(
          shiftLabel: l10n.morningShift,
          attendanceDone: attendanceDone,
          loadDone: loadDone,
          attendanceLabel: l10n.attendanceStartDay,
          loadLabel: l10n.confirmStock,
        ),
        const SizedBox(height: 14),
        AttendanceButton(
          label: attendanceDone
              ? l10n.attendanceDone
              : l10n.attendanceStartDay,
          loading: _loading && !attendanceDone,
          enabled: !_loading && !attendanceDone,
          done: attendanceDone,
          onPressed: attendanceDone
              ? null
              : () => _run(
                  () => context.read<TrackerSessionCubit>().stampAttendance(),
                ),
        ),
        const SizedBox(height: 8),
        DayHomeHint(l10n.mustConfirmStock),
        const SizedBox(height: 20),
        TotalsCard(master: master, l10n: l10n),
        const SizedBox(height: 14),
        InventoryCard(
          master: master,
          isAr: isAr,
          qty: _qty,
          checked: _lineOk,
          confirmed: loadDone,
          badge: loadDone ? l10n.matched : l10n.underReview,
          onCheck: (id) => _toggleLine(master, id),
          onSelectAll: () => _toggleSelectAll(master),
          l10n: l10n,
        ),
        const SizedBox(height: 16),
        if (!loadDone)
          TrackerPrimaryButton(
            label: l10n.confirmStock,
            icon: Icons.inventory_2,
            loading: _loading,
            onPressed: _lineOk.length == master.load.lines.length
                ? () => _confirmStock(master)
                : () {},
          ),
        if (loadDone) ...[
          TrackerPrimaryButton(
            label: l10n.startSelling,
            icon: Icons.route,
            onPressed: attendanceDone
                ? () => TrackerNavigator.goToTab(context, TrackerTabId.route)
                : () {},
          ),
          if (!attendanceDone) ...[
            const SizedBox(height: 8),
            DayHomeHint(l10n.attendanceStartDay),
          ],
          if (attendanceDone) ...[
            const SizedBox(height: 12),
            TrackerPrimaryButton(
              label: shift?.cashierConfirmed == true
                  ? l10n.dayClosed
                  : l10n.endDay,
              icon: shift?.cashierConfirmed == true
                  ? Icons.verified
                  : Icons.logout,
              color: shift?.cashierConfirmed == true
                  ? TrackerColors.success
                  : TrackerColors.fillDeep,
              loading:
                  _loading &&
                  shift?.settled == true &&
                  shift?.cashierConfirmed != true,
              onPressed: _endDay,
            ),
            if (shift?.settled != true) ...[
              const SizedBox(height: 8),
              DayHomeHint(l10n.mustCollectFirst),
            ],
          ],
        ],
      ],
    );
  }
}
