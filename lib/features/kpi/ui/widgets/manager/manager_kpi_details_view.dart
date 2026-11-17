import 'package:flutter/material.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_employee_feedback_section.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_manager_score_actions.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/shared/kpi_score_details_shell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Manager KPI detail: edit scores + draft/save/confirm (no feedback submit).
class ManagerKpiDetailsView extends StatelessWidget {
  const ManagerKpiDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KpiScoreDetailsShell(
      canEditManagerScores: true,
      listFooter: (context, detail, state, cubit) {
        return KpiEmployeeFeedbackSection(
          existingFeedback: detail.feedback,
          canSubmit: false,
          isSaving: state.isSaving,
          onSubmit: cubit.submitFeedback,
          l10n: l10n,
        );
      },
      bottomBar: (context, detail, state, cubit) {
        final showDraftAndSave = cubit.canSaveScores;
        final showConfirm = cubit.canConfirmScores;
        if (!showDraftAndSave && !showConfirm) return null;
        return KpiManagerScoreActions(
          isSaving: state.isSaving,
          showDraftAndSave: showDraftAndSave,
          showConfirm: showConfirm,
          onDraft: cubit.saveDraft,
          onSave: cubit.save,
          onConfirm: cubit.confirm,
          l10n: l10n,
        );
      },
    );
  }
}
