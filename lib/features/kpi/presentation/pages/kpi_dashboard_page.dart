import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_record.dart';
import 'package:giroz_erp/features/kpi/presentation/pages/kpi_details_page.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/dashboard/kpi_add_sheet.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/dashboard/kpi_filter_result.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/dashboard/kpi_search_filter_sheet.dart';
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
    final result = await showModalBottomSheet<KpiFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => KpiSearchFilterSheet(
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
      builder: (_) => const KpiAddSheet(),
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
