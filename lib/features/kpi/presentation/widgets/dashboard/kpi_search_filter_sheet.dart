import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_record.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/dashboard/kpi_filter_result.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/dashboard/kpi_form_controls.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class KpiSearchFilterSheet extends StatefulWidget {
  const KpiSearchFilterSheet({
    super.key,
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
  State<KpiSearchFilterSheet> createState() => _KpiSearchFilterSheetState();
}

class _KpiSearchFilterSheetState extends State<KpiSearchFilterSheet> {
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
                          child: KpiDropdownField<KpiStatus?>(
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
                          child: KpiDropdownField<bool>(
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
                          child: KpiDateField(
                            label: l10n.fromDate,
                            value: _from == null ? null : fmt.format(_from!),
                            onTap: () => _pick(from: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: KpiDateField(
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
                          const KpiFilterResult(reset: true),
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
                          KpiFilterResult(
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
