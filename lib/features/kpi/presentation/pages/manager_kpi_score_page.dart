import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_score_expandable_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiScorePage extends StatelessWidget {
  const ManagerKpiScorePage({
    super.key,
    required this.employeeId,
    required this.scoreId,
  });

  final String employeeId;
  final String scoreId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ManagerKpiDetailCubit>()
        ..load(employeeId: employeeId, scoreId: scoreId),
      child: const _ScoreScaffold(),
    );
  }
}

class _ScoreScaffold extends StatelessWidget {
  const _ScoreScaffold();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<ManagerKpiDetailCubit, ManagerKpiDetailState>(
      listenWhen: (p, n) =>
          p.actionMessage != n.actionMessage || p.errorMessage != n.errorMessage,
      listener: (context, state) {
        final msg = state.actionMessage ?? state.errorMessage;
        if (msg == null || msg.isEmpty) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      },
      builder: (context, state) {
        final score = state.score;
        final canEdit = state.canEdit;

        return Scaffold(
          backgroundColor: isDark ? scheme.surface : AppColors.background,
          appBar: AppBar(
            backgroundColor: isDark ? scheme.surface : AppColors.backgroundDeep,
            elevation: 0,
            title: Text(
              score?.name ?? l10n.hrKpi,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: isDark ? scheme.onSurface : AppColors.secondary,
              ),
            ),
            actions: [
              if (canEdit)
                TextButton(
                  onPressed: state.isSaving
                      ? null
                      : () => context.read<ManagerKpiDetailCubit>().confirm(),
                  child: Text(l10n.confirm),
                ),
            ],
          ),
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : score == null
                  ? Center(
                      child: Text(state.errorMessage ?? l10n.errorGeneric),
                    )
                  : ManagerKpiScoreExpandableBody(
                      score: score,
                      canEdit: canEdit,
                    ),
        );
      },
    );
  }
}
