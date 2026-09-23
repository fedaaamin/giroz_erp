import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';

class CrmLeadLookups extends Equatable {
  const CrmLeadLookups({
    this.stages = const [],
    this.customers = const [],
    this.salesUsers = const [],
    this.deleteReasons = const [],
  });

  static const empty = CrmLeadLookups();

  final List<CrmPipelineStage> stages;
  final List<CrmNamedOption> customers;
  final List<CrmNamedOption> salesUsers;
  final List<CrmNamedOption> deleteReasons;

  @override
  List<Object?> get props => [stages, customers, salesUsers, deleteReasons];
}
