import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiSearchPanel extends StatefulWidget {
  const ManagerKpiSearchPanel({
    super.key,
    required this.state,
    required this.isDark,
    required this.scheme,
    required this.l10n,
  });

  final ManagerKpiListState state;
  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;

  @override
  State<ManagerKpiSearchPanel> createState() => _ManagerKpiSearchPanelState();
}

class _ManagerKpiSearchPanelState extends State<ManagerKpiSearchPanel> {
  late final TextEditingController _query;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.state.query);
  }

  @override
  void didUpdateWidget(covariant ManagerKpiSearchPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.query != _query.text) {
      _query.text = widget.state.query;
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  InputDecoration _fieldDeco({required String label, required String hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: widget.isDark
          ? widget.scheme.surfaceContainerHigh
          : AppColors.backgroundDeep,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ManagerKpiListCubit>();
    final state = widget.state;
    final l10n = widget.l10n;
    final isDark = widget.isDark;
    final scheme = widget.scheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: isDark ? scheme.surfaceContainerHigh : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              autofocus: true,
              controller: _query,
              onChanged: cubit.setQuery,
              textInputAction: TextInputAction.search,
              decoration: _fieldDeco(
                label: l10n.search,
                hint: l10n.search,
              ).copyWith(prefixIcon: const Icon(Icons.search_rounded)),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: state.position,
              isExpanded: true,
              decoration: _fieldDeco(
                label: l10n.position,
                hint: l10n.choosePosition,
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text(l10n.choosePosition),
                ),
                for (final p in state.positions)
                  DropdownMenuItem<String>(value: p, child: Text(p)),
              ],
              onChanged: cubit.setPosition,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: state.department,
              isExpanded: true,
              decoration: _fieldDeco(
                label: l10n.department,
                hint: l10n.chooseDepartment,
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text(l10n.chooseDepartment),
                ),
                for (final d in state.departments)
                  DropdownMenuItem<String>(value: d, child: Text(d)),
              ],
              onChanged: cubit.setDepartment,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: cubit.resetFilters,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                ),
                child: Text(l10n.reset),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
