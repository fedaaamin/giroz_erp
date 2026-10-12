import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';

abstract final class LeadCustomerKey {
  static String cardKey(LeadCard card) {
    return _key(
      customerId: card.customerId,
      customerName: card.customerName,
      title: card.title,
      id: card.id,
    );
  }

  static String _key({
    required String customerId,
    required String customerName,
    required String title,
    required String id,
  }) {
    final idValue = customerId.trim();
    if (idValue.isNotEmpty) return idValue.toLowerCase();
    final name = customerName.trim();
    if (name.isNotEmpty) return name.toLowerCase();
    final titleValue = title.trim();
    if (titleValue.isNotEmpty) return titleValue.toLowerCase();
    return id.trim().toLowerCase();
  }

  static String cardClosedAmountId(LeadCard card) {
    final customerId = card.customerId.trim();
    if (customerId.isNotEmpty) return customerId;
    return card.id.trim();
  }

  /// Card `ClosedAmount`, or `ClosedLoseAmount` when closed amount is 0.
  static double cardClosedAmount(LeadCard card) {
    if (card.closedAmount != 0) return card.closedAmount;
    return card.closedLoseAmount;
  }

  static int closedCardCount(
    List<LeadCard> cards,
    String customerId,
    Map<String, CrmPipelineStageLookUp> stageById,
  ) {
    final id = customerId.trim();
    if (id.isEmpty) return 0;
    var count = 0;
    for (final card in cards) {
      final stage = stageById[card.statusId]?.stage;
      if (stage == null || !stage.isClosed) continue;
      if (cardClosedAmountId(card) != id) continue;
      count++;
    }
    return count;
  }

  /// Sum of closed card amounts for one customer. Win and lose both count.
  static double totalForClosedCards(
    List<LeadCard> cards,
    String customerId,
    Map<String, CrmPipelineStageLookUp> stageById,
  ) {
    final id = customerId.trim();
    if (id.isEmpty) return 0;
    var total = 0.0;
    for (final card in cards) {
      final stage = stageById[card.statusId]?.stage;
      if (stage == null || !stage.isClosed) continue;
      if (cardClosedAmountId(card) != id) continue;
      total += cardClosedAmount(card);
    }
    return total;
  }

  static List<List<LeadCard>> groupCardsByCustomer(List<LeadCard> cards) {
    final map = <String, List<LeadCard>>{};
    for (final card in cards) {
      final customerKey = cardKey(card);
      map.putIfAbsent(customerKey, () => []).add(card);
    }
    final groups = map.values.toList(growable: false);
    for (final group in groups) {
      group.sort((a, b) {
        final aDate = a.createdAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    }
    groups.sort((a, b) {
      final aDate =
          a.first.createdAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          b.first.createdAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return groups;
  }
}
