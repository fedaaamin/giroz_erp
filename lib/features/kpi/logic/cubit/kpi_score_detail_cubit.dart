import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_team_score_update.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_state.dart';

export 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_state.dart';

class KpiScoreDetailCubit extends Cubit<KpiScoreDetailState> {
  KpiScoreDetailCubit({
    required Future<KpiScoreDetailModel> Function(String id) fetchDetail,
    Future<void> Function({
      required String id,
      required bool isDraft,
      required List<KpiTeamScoreAttributeUpdate> attributes,
    })? saveDetail,
    Future<void> Function(String id)? confirmDetail,
    Future<void> Function({
      required String id,
      required String feedback,
    })? submitFeedback,
  })  : _fetchDetail = fetchDetail,
        _saveDetail = saveDetail,
        _confirmDetail = confirmDetail,
        _submitFeedback = submitFeedback,
        super(const KpiScoreDetailState());

  final Future<KpiScoreDetailModel> Function(String id) _fetchDetail;
  final Future<void> Function({
    required String id,
    required bool isDraft,
    required List<KpiTeamScoreAttributeUpdate> attributes,
  })? _saveDetail;
  final Future<void> Function(String id)? _confirmDetail;
  final Future<void> Function({
    required String id,
    required String feedback,
  })? _submitFeedback;

  String? _id;

  bool get canSaveScores => _saveDetail != null && state.canEdit;
  bool get canConfirmScores => _confirmDetail != null && state.canConfirm;
  bool get canSubmitFeedbackAction =>
      _submitFeedback != null && state.canSubmitFeedback;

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
    if (!next.add(id)) next.remove(id);
    emit(state.copyWith(expandedCategoryIds: next));
  }

  void updateManagerScore(String attributeId, String raw) {
    final trimmed = raw.trim();
    final score = trimmed.isEmpty ? null : int.tryParse(trimmed);
    final current =
        state.managerDrafts[attributeId] ?? const KpiManagerAttributeDraft();
    final next =
        Map<String, KpiManagerAttributeDraft>.from(state.managerDrafts);
    next[attributeId] = current.copyWith(
      managerScore: score,
      clearScore: score == null,
    );
    emit(state.copyWith(managerDrafts: next, clearAction: true));
  }

  void updateManagerComment(String attributeId, String raw) {
    final current =
        state.managerDrafts[attributeId] ?? const KpiManagerAttributeDraft();
    final next =
        Map<String, KpiManagerAttributeDraft>.from(state.managerDrafts);
    next[attributeId] = current.copyWith(managerComment: raw);
    emit(state.copyWith(managerDrafts: next, clearAction: true));
  }

  Future<void> saveDraft() => _submit(isDraft: true);

  Future<void> save() => _submit(isDraft: false);

  Future<void> confirm() async {
    final confirm = _confirmDetail;
    final id = _id;
    if (confirm == null || id == null || !state.canConfirm) return;
    await _runMutation(
      work: () => confirm(id),
      successMessage: 'Confirmed',
      failureMessage: 'Failed to confirm KPI scores',
      reloadAfter: true,
    );
  }

  Future<void> submitFeedback(String feedback) async {
    final submit = _submitFeedback;
    final id = _id;
    final trimmed = feedback.trim();
    if (submit == null || id == null || !state.canSubmitFeedback) return;
    if (trimmed.isEmpty) return;
    await _runMutation(
      work: () => submit(id: id, feedback: trimmed),
      successMessage: 'Feedback submitted',
      failureMessage: 'Failed to submit feedback',
      reloadAfter: true,
    );
  }

  Future<void> _submit({required bool isDraft}) async {
    final save = _saveDetail;
    final id = _id;
    final detail = state.detail;
    if (save == null || id == null || detail == null) return;
    if (!state.canEdit) return;
    await _runMutation(
      work: () => save(
        id: id,
        isDraft: isDraft,
        attributes: _buildAttributes(detail),
      ),
      successMessage: isDraft ? 'Draft saved' : 'Saved',
      failureMessage: 'Failed to save KPI scores',
      reloadAfter: true,
    );
  }

  Future<void> _runMutation({
    required Future<void> Function() work,
    required String successMessage,
    required String failureMessage,
    bool reloadAfter = false,
  }) async {
    emit(
      state.copyWith(
        isSaving: true,
        clearError: true,
        clearAction: true,
      ),
    );
    try {
      await work();
      if (isClosed) return;
      if (reloadAfter) {
        final id = _id;
        if (id != null) await load(id);
        if (isClosed) return;
      }
      emit(
        state.copyWith(
          isSaving: false,
          actionMessage: successMessage,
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
          errorMessage: failureMessage,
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
