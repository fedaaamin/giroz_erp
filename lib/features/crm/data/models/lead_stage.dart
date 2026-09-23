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
      'firstact' || 'firstaction' || 'contact' || 'contacted' =>
        LeadStage.firstAct,
      'secondact' || 'secondaction' || 'proposal' || 'qualified' =>
        LeadStage.secondAct,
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
  static bool canDrop({
    required LeadStage from,
    required LeadStage to,
  }) =>
      from.canMoveTo(to);

  /// Ordered gates to present (blocked => single gate).
  static List<StageMoveGate> gatesFor({
    required LeadStage from,
    required LeadStage to,
  }) {
    if (!from.canMoveTo(to)) return const [StageMoveGate.blocked];

    final gates = <StageMoveGate>[];

    if (to == LeadStage.quotation && from.order < LeadStage.quotation.order) {
      gates.add(StageMoveGate.quotationDetails);
    }
    if (from == LeadStage.quotation && to == LeadStage.negotiate) {
      gates.add(StageMoveGate.negotiateConfirm);
    } else if (from.leavesQuotation(to)) {
      gates.add(StageMoveGate.quotationFreeze);
    }
    if (to == LeadStage.closedWon) {
      gates.add(StageMoveGate.closedWonSalesOrderConfirm);
    }
    if (from.wouldSkip(to) && !to.isClosed) {
      gates.add(StageMoveGate.skipWarning);
    }
    if (from.wouldSkip(to) && to.isClosed) {
      gates.add(StageMoveGate.skipWarning);
    }
    if (to == LeadStage.closedWon) {
      gates.add(StageMoveGate.closedWonDetails);
    }
    if (to == LeadStage.closedLost) {
      gates.add(StageMoveGate.closedLostReason);
    }
    if (gates.isEmpty) return const [StageMoveGate.direct];
    return gates;
  }
}
