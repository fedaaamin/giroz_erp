/// CRM pipeline stages in forward-only order.
enum LeadStage {
  lead,
  firstAct,
  secondAct,
  quotation,
  negotiate,
  closedWon,
  closedLost;

  int get order => index;

  bool get isClosed =>
      this == LeadStage.closedWon || this == LeadStage.closedLost;

  bool get isTerminal => isClosed;

  /// Edit/delete allowed only before quotation.
  bool get canEditOrDelete => order < LeadStage.quotation.order;

  String get id => name;

  /// Short rail label (matches mock).
  String get railLabel => switch (this) {
    LeadStage.lead => 'LEAD',
    LeadStage.firstAct => 'FIRST ACTION',
    LeadStage.secondAct => 'SECOND ACTION',
    LeadStage.quotation => 'QUOTATION',
    LeadStage.negotiate => 'NEGOTIATE',
    LeadStage.closedWon => 'WIN',
    LeadStage.closedLost => 'LOSE',
  };

  String get badgeLabel => switch (this) {
    LeadStage.lead => 'LEAD',
    LeadStage.firstAct => 'FIRST ACTION',
    LeadStage.secondAct => 'SECOND ACTION',
    LeadStage.quotation => 'QUOTATION',
    LeadStage.negotiate => 'NEGOTIATE',
    LeadStage.closedWon => 'WIN',
    LeadStage.closedLost => 'LOSE',
  };

  static LeadStage? fromPersisted(String raw) {
    final key = raw.trim().toLowerCase().replaceAll(' ', '');
    return switch (key) {
      'lead' || 'new' => LeadStage.lead,
      'firstact' ||
      'firstaction' ||
      'contact' ||
      'contacted' => LeadStage.firstAct,
      'secondact' ||
      'secondaction' ||
      'proposal' ||
      'qualified' => LeadStage.secondAct,
      'quotation' || 'quoted' => LeadStage.quotation,
      'negotiate' || 'negotiation' => LeadStage.negotiate,
      'closedwon' || 'win' || 'won' => LeadStage.closedWon,
      'closedlost' || 'lose' || 'lost' => LeadStage.closedLost,
      _ => null,
    };
  }

  /// Forward-only: target must be strictly ahead in the pipeline.
  bool canMoveTo(LeadStage target) {
    if (isTerminal) return false;
    if (target == this) return false;
    return target.order > order;
  }

  bool wouldSkip(LeadStage target) => target.order > order + 1;

  bool leavesQuotation(LeadStage target) =>
      this == LeadStage.quotation && target.order > LeadStage.quotation.order;
}

/// Loss reasons for CLOSED LOST.
enum LeadLossReason {
  highPrice,
  competitor,
  noResponse,
  budget,
  timing,
  other;

  String get label => switch (this) {
    LeadLossReason.highPrice => 'High Price',
    LeadLossReason.competitor => 'Competitor',
    LeadLossReason.noResponse => 'No Response',
    LeadLossReason.budget => 'Budget Constraints',
    LeadLossReason.timing => 'Bad Timing',
    LeadLossReason.other => 'Other',
  };
}

/// Gates the UI must satisfy before a stage move is committed.
enum StageMoveGate {
  blocked,

  /// Past quotation stage with no quotation number — must create QTN first.
  quotationRequired,
  quotationDetails,
  negotiateConfirm,
  closedWonSalesOrderConfirm,
  quotationFreeze,
  skipWarning,
  closedWonDetails,
  closedLostReason,
  direct,
}

abstract final class StageTransitionPolicy {
  /// Forward-only by pipeline `IntField` / [fromSortOrder] → [toSortOrder].
  ///
  /// Custom stage names (e.g. teeest) share no enum order — board sort wins.
  static bool canDropForward({
    required LeadStage fromStage,
    required int fromSortOrder,
    required int toSortOrder,
    required bool sameColumn,
  }) {
    if (fromStage.isTerminal) return false;
    if (sameColumn) return false;
    return toSortOrder > fromSortOrder;
  }

  /// Legacy enum-only check. Prefer [canDropForward] with lookup sort order.
  static bool canDrop({required LeadStage from, required LeadStage to}) =>
      from.canMoveTo(to);

  /// Ordered gates to present (blocked => single gate).
  ///
  /// Quotation create/confirm come from the `StageLookUp` row, not the stage name.
  static List<StageMoveGate> gatesFor({
    required LeadStage from,
    required LeadStage to,
    required bool toIsQuotation,
    required bool toConfirmQuotation,
    required bool toIsSalesOrder,
    int? fromSortOrder,
    int? toSortOrder,
    bool? skipsStages,
    bool toIsClosedLose = false,
  }) {
    final hasPipelineOrder = fromSortOrder != null && toSortOrder != null;
    final canMove = hasPipelineOrder
        ? canDropForward(
            fromStage: from,
            fromSortOrder: fromSortOrder,
            toSortOrder: toSortOrder,
            sameColumn: false,
          )
        : from.canMoveTo(to);
    if (!canMove) return const [StageMoveGate.blocked];

    final gates = <StageMoveGate>[];

    if (toIsQuotation) {
      gates.add(StageMoveGate.quotationDetails);
    }
    if (toConfirmQuotation) {
      gates.add(StageMoveGate.quotationFreeze);
    }
    if (toIsSalesOrder) {
      gates.add(StageMoveGate.closedWonSalesOrderConfirm);
      gates.add(StageMoveGate.closedWonDetails);
    }
    final skips = skipsStages ?? from.wouldSkip(to);
    if (skips) {
      gates.add(StageMoveGate.skipWarning);
    }
    if (toIsClosedLose || to == LeadStage.closedLost) {
      gates.add(StageMoveGate.closedLostReason);
    }
    if (gates.isEmpty) return const [StageMoveGate.direct];
    return gates;
  }
}
