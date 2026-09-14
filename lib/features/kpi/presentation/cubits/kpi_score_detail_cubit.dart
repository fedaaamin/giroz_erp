import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/network/api_exception.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/domain/usecases/employee_kpi_usecases.dart';

enum KpiScoreDetailStatus { initial, loading, ready, failure }

class KpiScoreDetailState extends Equatable {
  const KpiScoreDetailState({
    this.status = KpiScoreDetailStatus.initial,
    this.detail,
    this.errorMessage,
    this.expandedCategoryIds = const {},
  });

  final KpiScoreDetailStatus status;
  final KpiScoreDetailModel? detail;
  final String? errorMessage;
  final Set<String> expandedCategoryIds;

  bool get isLoading => status == KpiScoreDetailStatus.loading;
  bool get hasError => status == KpiScoreDetailStatus.failure;

  KpiScoreDetailState copyWith({
    KpiScoreDetailStatus? status,
    KpiScoreDetailModel? detail,
    String? errorMessage,
    Set<String>? expandedCategoryIds,
    bool clearError = false,
  }) {
    return KpiScoreDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      expandedCategoryIds: expandedCategoryIds ?? this.expandedCategoryIds,
    );
  }

  @override
  List<Object?> get props =>
      [status, detail, errorMessage, expandedCategoryIds];
}

class KpiScoreDetailCubit extends Cubit<KpiScoreDetailState> {
  KpiScoreDetailCubit({required GetKpiScoreDetail getDetail})
      : _getDetail = getDetail,
        super(const KpiScoreDetailState());

  final GetKpiScoreDetail _getDetail;
  String? _id;

  Future<void> load(String id) async {
    _id = id;
    emit(state.copyWith(status: KpiScoreDetailStatus.loading, clearError: true));
    try {
      final detail = await _getDetail(id);
      if (isClosed) return;
      final expanded = <String>{
        if (detail.categories.isNotEmpty) detail.categories.first.id,
      };
      emit(
        state.copyWith(
          status: KpiScoreDetailStatus.ready,
          detail: detail,
          expandedCategoryIds: expanded,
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
}
