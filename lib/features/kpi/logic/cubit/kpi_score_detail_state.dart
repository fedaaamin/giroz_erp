import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';

enum KpiScoreDetailStatus { initial, loading, ready, failure }

class KpiManagerAttributeDraft extends Equatable {
  const KpiManagerAttributeDraft({
    this.managerScore,
    this.managerComment,
  });

  final int? managerScore;
  final String? managerComment;

  KpiManagerAttributeDraft copyWith({
    int? managerScore,
    String? managerComment,
    bool clearScore = false,
  }) {
    return KpiManagerAttributeDraft(
      managerScore: clearScore ? null : (managerScore ?? this.managerScore),
      managerComment: managerComment ?? this.managerComment,
    );
  }

  @override
  List<Object?> get props => [managerScore, managerComment];
}

class KpiScoreDetailState extends Equatable {
  const KpiScoreDetailState({
    this.status = KpiScoreDetailStatus.initial,
    this.detail,
    this.errorMessage,
    this.actionMessage,
    this.expandedCategoryIds = const {},
    this.managerDrafts = const {},
    this.isSaving = false,
  });

  final KpiScoreDetailStatus status;
  final KpiScoreDetailModel? detail;
  final String? errorMessage;
  final String? actionMessage;
  final Set<String> expandedCategoryIds;
  final Map<String, KpiManagerAttributeDraft> managerDrafts;
  final bool isSaving;

  bool get isLoading => status == KpiScoreDetailStatus.loading;
  bool get hasError => status == KpiScoreDetailStatus.failure;
  bool get canEdit => detail?.canEdit == true;
  bool get canConfirm => detail?.canConfirm == true;
  bool get canSubmitFeedback => detail?.canSubmitFeedback == true;

  KpiScoreDetailState copyWith({
    KpiScoreDetailStatus? status,
    KpiScoreDetailModel? detail,
    String? errorMessage,
    String? actionMessage,
    Set<String>? expandedCategoryIds,
    Map<String, KpiManagerAttributeDraft>? managerDrafts,
    bool? isSaving,
    bool clearError = false,
    bool clearAction = false,
  }) {
    return KpiScoreDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage: clearAction ? null : (actionMessage ?? this.actionMessage),
      expandedCategoryIds: expandedCategoryIds ?? this.expandedCategoryIds,
      managerDrafts: managerDrafts ?? this.managerDrafts,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
        status,
        detail,
        errorMessage,
        actionMessage,
        expandedCategoryIds,
        managerDrafts,
        isSaving,
      ];
}
