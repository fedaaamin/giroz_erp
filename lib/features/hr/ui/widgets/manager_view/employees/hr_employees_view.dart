import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/claims/hr_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/hr/data/models/employee/employee.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_details_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employees_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employees_state.dart';
import 'package:giroz_erp/features/hr/ui/screens/manager_view/employee_details_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/employees/hr_employee_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/employees/hr_employees_chips.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/employees/hr_employee_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/employees/hr_employee_filter_sheet.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:url_launcher/url_launcher.dart';

class HrEmployeesView extends StatelessWidget {
  const HrEmployeesView({super.key});

  Future<void> _openFilters(BuildContext context) async {
    final cubit = context.read<EmployeesCubit>();
    if (!cubit.state.lookupsLoaded) {
      await cubit.loadFilterLookups(force: true);
    }
    if (!context.mounted) return;
    final state = cubit.state;
    final result = await showHrFilterSheet<HrEmployeeFilterResult>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: HrEmployeeFilterSheet(
          initialQuery: state.query,
          departmentId: state.departmentId,
          positionId: state.positionId,
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.reset) {
      await cubit.resetFilters();
      return;
    }
    await cubit.applyFilters(
      query: result.query,
      departmentId: result.departmentId,
      positionId: result.positionId,
    );
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _openEmployeeDetails(BuildContext context, Employee employee) {
    final claims = context.read<ClaimsCubit>().state;
    if (!HrClaimAccess.canOpenEmployeeDetails(claims)) {
      _snack(context, AppLocalizations.of(context).errorGeneric);
      return;
    }
    Navigator.of(context).push<void>(
      AppPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => sl<EmployeeDetailsCubit>()..load(employee.id),
          child: EmployeeDetailsPage(employee: employee),
        ),
      ),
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
                FilledButton(onPressed: cubit.load, child: Text(l10n.retry)),
              ],
            ),
          );
        }

        final employees = state.visibleItems;

        return AppPullRefresh(
          onRefresh: () async {
            await Future.wait([
              cubit.loadFilterLookups(force: true),
              cubit.load(),
            ]);
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        HrEmployeesFiltersChip(
                          onTap: () => _openFilters(context),
                        ),
                        const SizedBox(width: 8),
                        Center(
                          child: Container(
                            width: 1,
                            height: 24,
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ...state.lookups.departments.map((dept) {
                          final selected = state.departmentId == dept.id;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: HrDeptChip(
                              label: dept.name,
                              selected: selected,
                              onTap: () => cubit.toggleDepartmentChip(dept.id),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              if (employees.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      l10n.noResults,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverList.separated(
                    itemCount: employees.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final employee = employees[index];
                      return HrEmployeeCard(
                        employee: employee,
                        isDark: isDark,
                        scheme: scheme,
                        onCall: () async {
                          final phone = employee.phone;
                          if (phone == null || phone.isEmpty) {
                            _snack(context, l10n.crmNoPhone);
                            return;
                          }
                          final dialNumber = phone.replaceAll(
                            RegExp(r'[^\d+]'),
                            '',
                          );
                          if (dialNumber.isEmpty) {
                            _snack(context, l10n.crmNoPhone);
                            return;
                          }
                          await launchUrl(Uri.parse('tel:$dialNumber'));
                        },
                        onMail: () async {
                          final email = employee.email.trim();
                          if (email.isEmpty) return;
                          await launchUrl(
                            Uri(scheme: 'mailto', path: email),
                          );
                        },
                        onTap: () => _openEmployeeDetails(context, employee),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
