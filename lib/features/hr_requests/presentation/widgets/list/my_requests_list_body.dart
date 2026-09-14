import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/my_request_list_card.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/my_requests_filters_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyRequestsListBody extends StatelessWidget {
  const MyRequestsListBody({
    super.key,
    required this.searchCtrl,
    required this.fieldDeco,
    required this.onOpenDetails,
    required this.onOpenEdit,
    required this.onConfirmDelete,
  });

  final TextEditingController searchCtrl;
  final InputDecoration Function(ColorScheme scheme, bool isDark) fieldDeco;
  final void Function(EmployeeRequest item) onOpenDetails;
  final void Function(EmployeeRequest item) onOpenEdit;
  final void Function(EmployeeRequest item) onConfirmDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<MyRequestsCubit, MyRequestsState>(
      builder: (context, state) {
        final cubit = context.read<MyRequestsCubit>();
        final visible = state.visible;

        if (state.isLoading && state.apiItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.hasError && state.apiItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.errorMessage ?? l10n.errorGeneric),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: cubit.load,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              if (state.filtersOpen) ...[
                MyRequestsFiltersCard(
                  state: state,
                  deco: fieldDeco(scheme, isDark),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: searchCtrl,
                onChanged: cubit.setQuery,
                decoration: fieldDeco(scheme, isDark).copyWith(
                  hintText: l10n.searchByRequestTypeOrId,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.showingRequestsCount(visible.length).toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Center(
                    child: Text(
                      l10n.noResults,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  MyRequestListCard(
                    request: visible[i],
                    onDetails: () => onOpenDetails(visible[i]),
                    onEdit: visible[i].canEditOrCancel
                        ? () => onOpenEdit(visible[i])
                        : null,
                    onDelete: visible[i].canEditOrCancel
                        ? () => onConfirmDelete(visible[i])
                        : null,
                  ),
                ],
            ],
          ),
        );
      },
    );
  }
}

class MyRequestsFab extends StatelessWidget {
  const MyRequestsFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 16,
      child: FloatingActionButton(
        heroTag: null,
        onPressed: onPressed,
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        elevation: 8,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}
