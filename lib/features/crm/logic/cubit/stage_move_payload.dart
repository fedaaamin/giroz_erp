import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// Result of stage-move dialogs / gates before `moveLeadToStage`.
class StageMovePayload {
  const StageMovePayload({
    this.quotationNumber,
    this.estimatedValue,
    this.finalDealValue,
    this.closeDate,
    this.feedbackNotes,
    this.lossReason,
    this.freezeConfirmed = false,
    this.skipConfirmed = false,
    this.negotiateConfirmed = false,
    this.closedWonSalesOrderConfirmed = false,
    this.openQuotationForm = false,
  });

  final String? quotationNumber;
  final double? estimatedValue;
  final double? finalDealValue;
  final DateTime? closeDate;
  final String? feedbackNotes;
  final LeadLossReason? lossReason;
  final bool freezeConfirmed;
  final bool skipConfirmed;
  final bool negotiateConfirmed;
  final bool closedWonSalesOrderConfirmed;
  final bool openQuotationForm;

  StageMovePayload copyWith({
    String? quotationNumber,
    double? estimatedValue,
    double? finalDealValue,
    DateTime? closeDate,
    String? feedbackNotes,
    LeadLossReason? lossReason,
    bool? freezeConfirmed,
    bool? skipConfirmed,
    bool? negotiateConfirmed,
    bool? closedWonSalesOrderConfirmed,
    bool? openQuotationForm,
  }) {
    return StageMovePayload(
      quotationNumber: quotationNumber ?? this.quotationNumber,
      estimatedValue: estimatedValue ?? this.estimatedValue,
      finalDealValue: finalDealValue ?? this.finalDealValue,
      closeDate: closeDate ?? this.closeDate,
      feedbackNotes: feedbackNotes ?? this.feedbackNotes,
      lossReason: lossReason ?? this.lossReason,
      freezeConfirmed: freezeConfirmed ?? this.freezeConfirmed,
      skipConfirmed: skipConfirmed ?? this.skipConfirmed,
      negotiateConfirmed: negotiateConfirmed ?? this.negotiateConfirmed,
      closedWonSalesOrderConfirmed:
          closedWonSalesOrderConfirmed ?? this.closedWonSalesOrderConfirmed,
      openQuotationForm: openQuotationForm ?? this.openQuotationForm,
    );
  }
}
