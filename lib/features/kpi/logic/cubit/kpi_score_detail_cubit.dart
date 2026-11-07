import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_team_score_update.dart';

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

  /// Manager can enter scores while status is on the manager step.
  bool get canManagerScore {
    final name = (detail?.statusName ?? '').trim().toLowerCase();
    if (name.isEmpty || name == 'confirmed') return false;
    return name.contains('manager') && !name.contains('confirm');
  }

  /// Confirm for any confirmation status (manager/HR), not final Confirmed.
  bool get canConfirmScore {
    final name = (detail?.statusName ?? '').trim().toLowerCase();
    if (name.isEmpty || name == 'confirmed') return false;
    if (name.contains('manager') && !name.contains('confirm')) return true;
    return name.contains('confirm');
  }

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

class KpiScoreDetailCubit extends Cubit<KpiScoreDetailState> {
  KpiScoreDetailCubit({
    required Future<KpiScoreDetailModel> Function(String id) fetchDetail,
    Future<void> Function({
      required String id,
      required bool isDraft,
      required List<KpiTeamScoreAttributeUpdate> attributes,
    })? saveDetail,
  })  : _fetchDetail = fetchDetail,
        _saveDetail = saveDetail,
        super(const KpiScoreDetailState());

  final Future<KpiScoreDetailModel> Function(String id) _fetchDetail;
  final Future<void> Function({
    required String id,
    required bool isDraft,
    required List<KpiTeamScoreAttributeUpdate> attributes,
  })? _saveDetail;

  String? _id;

  bool get canSaveScores => _saveDetail != null && state.canManagerScore;

  bool get canConfirmScores => _saveDetail != null && state.canConfirmScore;

  Future<void> load(String id) async {
    _id = id;
    emit(
      state.copyWith(
        status: KpiScoreDetailStatus.loading,
        clearError: true,
        clearAction: true,
        isSaving: false,
      ),
    );
    try {
      final detail = await _fetchDetail(id);
      if (isClosed) return;
      final expanded = <String>{
        if (detail.categories.isNotEmpty) detail.categories.first.id,
      };
      emit(
        state.copyWith(
          status: KpiScoreDetailStatus.ready,
          detail: detail,
          expandedCategoryIds: expanded,
          managerDrafts: _seedDrafts(detail),
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiScoreDetailStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiScoreDetailStatus.failure,
          errorMessage: 'Failed to load KPI details',
        ),
      );
    }
  }

  Future<void> reload() async {
    final id = _id;
    if (id == null) return;
    await load(id);
  }

  void toggleCategory(String id) {
    final next = Set<String>.from(state.expandedCategoryIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    emit(state.copyWith(expandedCategoryIds: next));
  }

  void updateManagerScore(String attributeId, String raw) {
    final trimmed = raw.trim();
    final score = trimmed.isEmpty ? null : int.tryParse(trimmed);
    final current = state.managerDrafts[attributeId] ??
        const KpiManagerAttributeDraft();
    final next = Map<String, KpiManagerAttributeDraft>.from(state.managerDrafts);
    next[attributeId] = current.copyWith(
      managerScore: score,
      clearScore: score == null,
    );
    emit(state.copyWith(managerDrafts: next, clearAction: true));
  }

  void updateManagerComment(String attributeId, String raw) {
    final current = state.managerDrafts[attributeId] ??
        const KpiManagerAttributeDraft();
    final next = Map<String, KpiManagerAttributeDraft>.from(state.managerDrafts);
    next[attributeId] = current.copyWith(managerComment: raw);
    emit(state.copyWith(managerDrafts: next, clearAction: true));
  }

  /// Draft btn: drop typed scores, no PUT.
  Future<void> discardEdits() async {
    final id = _id;
    if (id == null) return;
    await load(id);
  }

  Future<void> saveDraft() => _submit(isDraft: true);

  Future<void> confirm() => _submit(isDraft: false);

  Future<void> _submit({required bool isDraft}) async {
    final save = _saveDetail;
    final id = _id;
    final detail = state.detail;
    if (save == null || id == null || detail == null) return;
    if (isDraft && !state.canManagerScore) return;
    if (!isDraft && !state.canConfirmScore) return;

    emit(
      state.copyWith(
        isSaving: true,
        clearError: true,
        clearAction: true,
      ),
    );
    try {
      await save(
        id: id,
        isDraft: isDraft,
        attributes: _buildAttributes(detail),
      );
      if (isClosed) return;
      await load(id);
      if (isClosed) return;
      emit(
        state.copyWith(
          isSaving: false,
          actionMessage: isDraft ? 'Draft saved' : 'Saved',
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to save KPI scores',
        ),
      );
    }
  }

  Map<String, KpiManagerAttributeDraft> _seedDrafts(
    KpiScoreDetailModel detail,
  ) {
    final drafts = <String, KpiManagerAttributeDraft>{};
    for (final category in detail.categories) {
      for (final attribute in category.attributes) {
        drafts[attribute.id] = KpiManagerAttributeDraft(
          managerScore: attribute.managerScore,
          managerComment: attribute.managerComment,
        );
      }
    }
    return drafts;
  }

  List<KpiTeamScoreAttributeUpdate> _buildAttributes(
    KpiScoreDetailModel detail,
  ) {
    final out = <KpiTeamScoreAttributeUpdate>[];
    for (final category in detail.categories) {
      for (final attribute in category.attributes) {
        final draft = state.managerDrafts[attribute.id];
        out.add(
          KpiTeamScoreAttributeUpdate(
            id: attribute.id,
            employeeScore: attribute.employeeScore,
            employeeComment: attribute.employeeComment,
            managerScore: draft?.managerScore ?? attribute.managerScore,
            managerComment: draft?.managerComment ?? attribute.managerComment,
          ),
        );
      }
    }
    return out;
  }
}
