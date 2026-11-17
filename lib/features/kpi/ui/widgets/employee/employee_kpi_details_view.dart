import 'package:flutter/material.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_employee_feedback_section.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/shared/kpi_score_details_shell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Employee KPI detail: feedback only (no manager edit/actions).
class EmployeeKpiDetailsView extends StatelessWidget {
  const EmployeeKpiDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KpiScoreDetailsShell(
      canEditManagerScores: false,
      listFooter: (context, detail, state, cubit) {
        return KpiEmployeeFeedbackSection(
          existingFeedback: detail.feedback,
          canSubmit: cubit.canSubmitFeedbackAction,
          isSaving: state.isSaving,
          onSubmit: cubit.submitFeedback,
          l10n: l10n,
        );
      },
    );
  }
}
