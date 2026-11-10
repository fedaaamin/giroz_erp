import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_category_card.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_summary_header.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_employee_feedback_section.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_manager_score_actions.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class KpiScoreDetailsView extends StatelessWidget {
  const KpiScoreDetailsView({
    super.key,
    this.isManagerReview = false,
  });

  final bool isManagerReview;

  static final _dateFmt = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return BlocListener<KpiScoreDetailCubit, KpiScoreDetailState>(
      listenWhen: (previous, current) =>
          previous.actionMessage != current.actionMessage ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        final message = state.actionMessage ?? state.errorMessage;
        if (message == null || message.isEmpty) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: Scaffold(
        backgroundColor: isDark ? scheme.surface : AppColors.background,
        appBar: AppBar(
          backgroundColor: isDark ? scheme.surface : AppColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(
            l10n.kpi,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<KpiScoreDetailCubit, KpiScoreDetailState>(
          builder: (context, state) {
            if (state.isLoading && state.detail == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.hasError && state.detail == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? l10n.errorGeneric),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () =>
                            context.read<KpiScoreDetailCubit>().reload(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              );
            }

            final detail = state.detail;
            if (detail == null) {
              return Center(child: Text(l10n.noKpisFound));
            }

            final cubit = context.read<KpiScoreDetailCubit>();
            final canEditManager =
                isManagerReview && detail.canEdit;
            final showDraftAndSave =
                isManagerReview && cubit.canSaveScores;
            final showConfirm =
                isManagerReview && cubit.canConfirmScores;
            final showActions = showDraftAndSave || showConfirm;

            return Column(
              children: [
                Expanded(
                  child: AppPullRefresh(
                    onRefresh: () => cubit.load(detail.id),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        showActions ? 16 : 32,
                      ),
                      children: [
                        EmployeeKpiSummaryHeader(
                          dateRange: _range(
                            detail.cycleStartDate,
                            detail.cycleEndDate,
                            l10n.notAvailable,
                          ),
                          statusName: detail.statusName ?? l10n.notAvailable,
                          managerName:
                              detail.managerName ?? l10n.notAvailable,
                          total: detail.totalScore,
                          employee: detail.totalEmployeeScore,
                          manager: detail.totalManagerScore,
                          l10n: l10n,
                        ),
                        const SizedBox(height: 12),
                        for (final category in detail.categories) ...[
                          EmployeeKpiCategoryCard(
                            category: category,
                            expanded: state.expandedCategoryIds
                                .contains(category.id),
                            isAr: isAr,
                            isDark: isDark,
                            scheme: scheme,
                            l10n: l10n,
                            canEditManagerScores: canEditManager,
                            onManagerScoreChanged: canEditManager
                                ? cubit.updateManagerScore
                                : null,
                            onManagerCommentChanged: canEditManager
                                ? cubit.updateManagerComment
                                : null,
                            onToggle: () =>
                                cubit.toggleCategory(category.id),
                          ),
                          const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 2),
                        KpiEmployeeFeedbackSection(
                          existingFeedback: detail.feedback,
                          canSubmit:
                              !isManagerReview && cubit.canSubmitFeedbackAction,
                          isSaving: state.isSaving,
                          onSubmit: cubit.submitFeedback,
                          l10n: l10n,
                        ),
                      ],
                    ),
                  ),
                ),
                if (showActions)
                  KpiManagerScoreActions(
                    isSaving: state.isSaving,
                    showDraftAndSave: showDraftAndSave,
                    showConfirm: showConfirm,
                    onDraft: cubit.saveDraft,
                    onSave: cubit.save,
                    onConfirm: cubit.confirm,
                    l10n: l10n,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _range(DateTime? start, DateTime? end, String empty) {
    if (start == null && end == null) return empty;
    if (start == null) return _dateFmt.format(end!);
    if (end == null) return _dateFmt.format(start);
    return '${_dateFmt.format(start)} - ${_dateFmt.format(end)}';
  }
}
