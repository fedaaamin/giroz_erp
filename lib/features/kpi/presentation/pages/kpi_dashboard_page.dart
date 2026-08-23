import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_record.dart';
import 'package:giroz_erp/features/kpi/presentation/pages/kpi_details_page.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/kpi_summary_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class KpiDashboardPage extends StatefulWidget {
  const KpiDashboardPage({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<KpiDashboardPage> createState() => _KpiDashboardPageState();
}

class _KpiDashboardPageState extends State<KpiDashboardPage> {
  late List<KpiRecord> _all;
  late List<KpiRecord> _visible;
  bool _filtersActive = false;

  String _query = '';
  KpiStatus? _statusFilter;
  bool _newestFirst = true;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _all = List.of(_seed);
    _applyFilters();
  }

  void _applyFilters() {
    var list = List<KpiRecord>.of(_all);
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((r) {
        final range =
            '${DateFormat('d MMM yyyy').format(r.startDate)} - ${DateFormat('d MMM yyyy').format(r.endDate)}'
                .toLowerCase();
        final status = switch (r.status) {
          KpiStatus.pendingManager => 'pending manager',
          KpiStatus.pendingEmployee => 'pending employee',
          KpiStatus.confirmed => 'confirmed',
        };
        return range.contains(q) || status.contains(q);
      }).toList();
    }
    if (_statusFilter != null) {
      list = list.where((r) => r.status == _statusFilter).toList();
    }
    if (_fromDate != null) {
      final from = DateTime(_fromDate!.year, _fromDate!.month, _fromDate!.day);
      list = list.where((r) => !r.endDate.isBefore(from)).toList();
    }
    if (_toDate != null) {
      final to = DateTime(_toDate!.year, _toDate!.month, _toDate!.day, 23, 59);
      list = list.where((r) => !r.startDate.isAfter(to)).toList();
    }
    list.sort(
      (a, b) => _newestFirst
          ? b.startDate.compareTo(a.startDate)
          : a.startDate.compareTo(b.startDate),
    );
    setState(() {
      _visible = list;
      _filtersActive = q.isNotEmpty ||
          _statusFilter != null ||
          _fromDate != null ||
          _toDate != null ||
          !_newestFirst;
    });
  }

  Future<void> _openSearch() async {
    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SearchFilterSheet(
        query: _query,
        status: _statusFilter,
        newestFirst: _newestFirst,
        fromDate: _fromDate,
        toDate: _toDate,
      ),
    );
    if (result == null || !mounted) return;
    if (result.reset) {
      _query = '';
      _statusFilter = null;
      _newestFirst = true;
      _fromDate = null;
      _toDate = null;
      _applyFilters();
      return;
    }
    _query = result.query;
    _statusFilter = result.status;
    _newestFirst = result.newestFirst;
    _fromDate = result.fromDate;
    _toDate = result.toDate;
    _applyFilters();
  }

  Future<void> _openAdd() async {
    final created = await showModalBottomSheet<KpiRecord>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddKpiSheet(),
    );
    if (created == null || !mounted) return;
    setState(() => _all = [created, ..._all]);
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        HrModuleAppBar(
          onHome: widget.onHome,
          title: l10n.kpi,
          searchActive: _filtersActive,
          onSearch: _openSearch,
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: _visible.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noKpisFound,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                        itemCount: _visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (context, i) {
                          final r = _visible[i];
                          return KpiSummaryCard(
                            record: r,
                            onTap: () => _openDetails(r),
                          );
                        },
                      ),
              ),
              Positioned(
                right: 20,
                bottom: 16,
                child: FloatingActionButton(
                  heroTag: null,
                  onPressed: _openAdd,
                  backgroundColor: const Color(0xFF2170E4),
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.add_rounded, size: 32),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openDetails(KpiRecord record) {
    Navigator.of(context, rootNavigator: true).push(
      AppPageRoute<void>(
        builder: (_) => KpiDetailsPage(record: record),
      ),
    );
  }
}

final _seed = <KpiRecord>[
  KpiRecord(
    id: '1',
    startDate: DateTime(2026, 6, 29),
    endDate: DateTime(2026, 6, 30),
    status: KpiStatus.pendingManager,
    employeeScore: 156,
  ),
  KpiRecord(
    id: '2',
    startDate: DateTime(2026, 4, 12),
    endDate: DateTime(2026, 4, 18),
    status: KpiStatus.confirmed,
    managerScore: 275,
  ),
  KpiRecord(
    id: '3',
    startDate: DateTime(2026, 6, 24),
    endDate: DateTime(2026, 6, 28),
    status: KpiStatus.pendingManager,
    employeeScore: 150,
  ),
  KpiRecord(
    id: '4',
    startDate: DateTime(2026, 4, 24),
    endDate: DateTime(2026, 5, 3),
    status: KpiStatus.pendingEmployee,
  ),
];

class _FilterResult {
  const _FilterResult({
    this.reset = false,
    this.query = '',
    this.status,
    this.newestFirst = true,
    this.fromDate,
    this.toDate,
  });

  final bool reset;
  final String query;
  final KpiStatus? status;
  final bool newestFirst;
  final DateTime? fromDate;
  final DateTime? toDate;
}

class _SearchFilterSheet extends StatefulWidget {
  const _SearchFilterSheet({
    required this.query,
    required this.status,
    required this.newestFirst,
    required this.fromDate,
    required this.toDate,
  });

  final String query;
  final KpiStatus? status;
  final bool newestFirst;
  final DateTime? fromDate;
  final DateTime? toDate;

  @override
  State<_SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<_SearchFilterSheet> {
  late final TextEditingController _queryCtrl;
  KpiStatus? _status;
  late bool _newestFirst;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController(text: widget.query);
    _status = widget.status;
    _newestFirst = widget.newestFirst;
    _from = widget.fromDate;
    _to = widget.toDate;
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool from}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (from ? _from : _to) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final fmt = DateFormat('yyyy-MM-dd');

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.searchAndFilter,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.search,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _queryCtrl,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: l10n.searchByDateOrStatus,
                        prefixIcon: const Icon(Icons.search_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _Drop<KpiStatus?>(
                            label: l10n.status,
                            value: _status,
                            items: [
                              (null, l10n.allStatuses),
                              (KpiStatus.pendingManager, l10n.pendingManager),
                              (KpiStatus.pendingEmployee, l10n.pendingEmployee),
                              (KpiStatus.confirmed, l10n.confirmed),
                            ],
                            onChanged: (v) => setState(() => _status = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Drop<bool>(
                            label: l10n.sortBy,
                            value: _newestFirst,
                            items: [
                              (true, l10n.newestFirst),
                              (false, l10n.oldestFirst),
                            ],
                            onChanged: (v) =>
                                setState(() => _newestFirst = v ?? true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _DateTap(
                            label: l10n.fromDate,
                            value: _from == null ? null : fmt.format(_from!),
                            onTap: () => _pick(from: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateTap(
                            label: l10n.toDate,
                            value: _to == null ? null : fmt.format(_to!),
                            onTap: () => _pick(from: false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: isDark
                    ? scheme.surfaceContainerLow
                    : const Color(0xFFEFF4FF),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(
                          context,
                          const _FilterResult(reset: true),
                        ),
                        child: Text(
                          l10n.reset,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          _FilterResult(
                            query: _queryCtrl.text,
                            status: _status,
                            newestFirst: _newestFirst,
                            fromDate: _from,
                            toDate: _to,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          l10n.applyFilters,
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddKpiSheet extends StatefulWidget {
  const _AddKpiSheet();

  @override
  State<_AddKpiSheet> createState() => _AddKpiSheetState();
}

class _AddKpiSheetState extends State<_AddKpiSheet> {
  DateTime? _start;
  DateTime? _end;
  String _targetType = 'Employee';
  String _statusLabel = 'Pending';
  final _valueCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void dispose() {
    _valueCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (start ? _start : _end) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  void _save() {
    final start = _start ?? DateTime.now();
    final end = _end ?? start.add(const Duration(days: 7));
    final score = int.tryParse(_valueCtrl.text.trim());
    final status = switch (_statusLabel) {
      'Confirmed' => KpiStatus.confirmed,
      'In Progress' => KpiStatus.pendingEmployee,
      _ => KpiStatus.pendingManager,
    };
    Navigator.pop(
      context,
      KpiRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startDate: start,
        endDate: end,
        status: status,
        targetType: _targetType,
        description: _descCtrl.text.trim(),
        employeeScore: _targetType == 'Employee' ? score : null,
        managerScore: _targetType == 'Manager' ? score : null,
        total: _targetType == 'Department' ? score : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final fmt = DateFormat('yyyy-MM-dd');

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.addNewKpi,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _DateTap(
                            label: l10n.startDate,
                            value: _start == null ? null : fmt.format(_start!),
                            onTap: () => _pick(start: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateTap(
                            label: l10n.endDate,
                            value: _end == null ? null : fmt.format(_end!),
                            onTap: () => _pick(start: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _Drop<String>(
                      label: l10n.targetType,
                      value: _targetType,
                      items: [
                        ('Employee', l10n.employee),
                        ('Manager', l10n.manager),
                        ('Department', l10n.department),
                      ],
                      onChanged: (v) =>
                          setState(() => _targetType = v ?? 'Employee'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.targetValue,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _valueCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: l10n.enterValue,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Drop<String>(
                      label: l10n.status,
                      value: _statusLabel,
                      items: [
                        ('Pending', l10n.pending),
                        ('Confirmed', l10n.confirmed),
                        ('In Progress', l10n.inProgress),
                      ],
                      onChanged: (v) =>
                          setState(() => _statusLabel = v ?? 'Pending'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.descriptionLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _descCtrl,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: l10n.enterKpiDescription,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: isDark
                    ? scheme.surfaceContainerLow
                    : const Color(0xFFEFF4FF),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          l10n.cancel,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          l10n.saveKpi,
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Drop<T> extends StatelessWidget {
  const _Drop({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        InputDecorator(
          decoration: InputDecoration(
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: value,
              items: [
                for (final item in items)
                  DropdownMenuItem(
                    value: item.$1,
                    child: Text(item.$2, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _DateTap extends StatelessWidget {
  const _DateTap({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
            child: Text(
              value ?? l10n.select,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: value == null
                    ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
                    : scheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
