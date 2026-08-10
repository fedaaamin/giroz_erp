/// CRM pipeline stages in forward-only order.
enum LeadStage {
  lead,
  quotation,
  firstAct,
  secondAct,
  negotiate,
  closedWon,
  closedLost;

  int get order => index;

  bool get isClosed =>
      this == LeadStage.closedWon || this == LeadStage.closedLost;

  bool get isTerminal => isClosed;

  String get id => name;

  /// Short rail label (matches mock).
  String get railLabel => switch (this) {
        LeadStage.lead => 'LEAD',
        LeadStage.quotation => 'QUOTATION',
        LeadStage.firstAct => 'FIRST ACT',
        LeadStage.secondAct => 'SECOND ACT',
        LeadStage.negotiate => 'NEGOTIATE',
        LeadStage.closedWon => 'WIN',
        LeadStage.closedLost => 'LOSE',
      };

  String get badgeLabel => switch (this) {
        LeadStage.lead => 'LEAD',
        LeadStage.quotation => 'QUOTATION',
        LeadStage.firstAct => 'FIRST ACT',
        LeadStage.secondAct => 'SECOND ACT',
        LeadStage.negotiate => 'NEGOTIATE',
        LeadStage.closedWon => 'CLOSED WON',
        LeadStage.closedLost => 'CLOSED LOST',
      };

  static LeadStage? fromPersisted(String raw) {
    final key = raw.trim().toLowerCase().replaceAll(' ', '');
    return switch (key) {
      'lead' || 'new' => LeadStage.lead,
      'quotation' || 'quoted' => LeadStage.quotation,
      'firstact' || 'firstaction' || 'contact' || 'contacted' =>
        LeadStage.firstAct,
      'secondact' || 'secondaction' || 'proposal' || 'qualified' =>
        LeadStage.secondAct,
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

    if (from == LeadStage.lead && to == LeadStage.quotation) {
      gates.add(StageMoveGate.quotationDetails);
    }
    if (from.leavesQuotation(to)) {
      gates.add(StageMoveGate.quotationFreeze);
    }
    if (from.wouldSkip(to) && !to.isClosed) {
      gates.add(StageMoveGate.skipWarning);
    }
    // Skipping into a closed stage still warns about skipped middles.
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
