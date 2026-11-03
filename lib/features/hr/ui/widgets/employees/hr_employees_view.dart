import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/hr_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/hr/data/models/employee.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee_details_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employees_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employees_state.dart';
import 'package:giroz_erp/features/hr/ui/screens/employee_details_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employees/hr_employee_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employees/hr_employees_chips.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employees/hr_employee_filter_sheet.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employees/hr_new_employee_sheet.dart';
import 'package:url_launcher/url_launcher.dart';


class HrEmployeesView extends StatelessWidget {
  const HrEmployeesView({super.key});

  Future<void> _openFilters(BuildContext context) async {
    final cubit = context.read<EmployeesCubit>();
    final state = cubit.state;
    final result = await showModalBottomSheet<HrEmployeeFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => HrEmployeeFilterSheet(
        initialQuery: state.query,
        department: state.filterDepartment,
        position: state.filterPosition,
        contractType: state.contractType,
        showTerminated: state.showTerminated,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.reset) {
      cubit.resetFilters();
      return;
    }
    cubit.applyFilters(
      query: result.query,
      department: result.department,
      position: result.position,
      contractType: result.contractType,
      showTerminated: result.showTerminated,
    );
  }

  Future<void> _openAdd(BuildContext context) async {
    final cubit = context.read<EmployeesCubit>();
    final created = await showModalBottomSheet<Employee>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => const HrNewEmployeeSheet(),
    );
    if (created == null || !context.mounted) return;
    await cubit.add(created);
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<EmployeesCubit, EmployeesState>(
      builder: (context, state) {
        final cubit = context.read<EmployeesCubit>();

        if (state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.hasError && state.items.isEmpty) {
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

        return Stack(
          children: [
            AppPullRefresh(
              onRefresh: cubit.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                children: [
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        HrEmployeesFiltersChip(onTap: () => _openFilters(context)),
                        const SizedBox(width: 8),
                        Center(
                          child: Container(
                            width: 1,
                            height: 24,
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ...cubit.departmentOptions.map((dept) {
                          final selected = state.departmentChip == dept;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: HrDeptChip(
                              label: dept,
                              selected: selected,
                              onTap: () => cubit.toggleDepartmentChip(dept),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (state.visibleItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Center(
                        child: Text(
                          l10n.noResults,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    )
                  else
                    ...state.visibleItems.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: HrEmployeeCard(
                          employee: e,
                          isDark: isDark,
                          scheme: scheme,
                          onCall: () async {
                            final phone = e.phone;
                            if (phone == null || phone.isEmpty) {
                              _snack(context, l10n.crmNoPhone);
                              return;
                            }
                            final dialNumber =
                                phone.replaceAll(RegExp(r'[^\d+]'), '');
                            if (dialNumber.isEmpty) {
                              _snack(context, l10n.crmNoPhone);
                              return;
                            }
                            await launchUrl(Uri.parse('tel:$dialNumber'));
                          },
                          onMail: () async {
                            final email = e.email.trim();
                            if (email.isEmpty) return;
                            await launchUrl(Uri(scheme: 'mailto', path: email));
                          },
                          onTap: () {
                            Navigator.of(context).push<void>(
                              AppPageRoute<void>(
                                builder: (_) => BlocProvider(
                                  create: (_) =>
                                      sl<EmployeeDetailsCubit>()..load(e.id),
                                  child: EmployeeDetailsPage(employee: e),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (HrClaimAccess.canAddEmployee(
              context.watch<ClaimsCubit>().state,
            ))
              Positioned(
                right: 16,
                bottom: 16,
                child: Material(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(18),
                  elevation: 0,
                  child: InkWell(
                    onTap: () => _openAdd(context),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.secondary.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
