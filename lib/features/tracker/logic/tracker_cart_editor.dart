import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Pure cart edits. No I/O, so every method is easy to test.
abstract final class TrackerCartEditor {
  /// Adds [qty] of [product]; merges with an existing line of the same UOM.
  static Cart addLine({
    required Cart cart,
    required Product product,
    required PriceList priceList,
    String? uomCode,
    double qty = 1,
  }) {
    final uom =
        product.uoms
            .where(
              (candidate) =>
                  candidate.code == (uomCode ?? product.baseUom.code),
            )
            .firstOrNull ??
        product.baseUom;
    final lines = [...cart.lines];
    final existingIndex = lines.indexWhere(
      (line) => line.productId == product.id && line.uomCode == uom.code,
    );
    if (existingIndex >= 0) {
      lines[existingIndex] = lines[existingIndex].copyWith(
        qty: lines[existingIndex].qty + qty,
      );
      return cart.copyWith(lines: lines);
    }
    lines.add(_newLine(product, priceList, uom, qty));
    return cart.copyWith(lines: lines);
  }

  /// Replaces a line. Negative quantity is clamped to zero.
  static Cart replaceLine(Cart cart, int index, CartLine line) {
    if (index < 0 || index >= cart.lines.length) return cart;
    final lines = [...cart.lines];
    lines[index] = line.qty < 0 ? line.copyWith(qty: 0) : line;
    return cart.copyWith(lines: lines);
  }

  static Cart removeLine(Cart cart, int index) {
    if (index < 0 || index >= cart.lines.length) return cart;
    final lines = [...cart.lines]..removeAt(index);
    return cart.copyWith(lines: lines);
  }

  /// Re-adds the customer's previous order lines using today's price list.
  static Cart addLastOrderLines({
    required Cart cart,
    required List<CartLine> lastOrderLines,
    required MasterData master,
  }) {
    final customerId = cart.customerId;
    final customer = master.customers
        .where((c) => c.id == customerId)
        .firstOrNull;
    final priceList = master.priceLists
        .where((list) => list.id == customer?.priceListId)
        .firstOrNull;
    if (priceList == null) return cart;
    var updatedCart = cart;
    for (final lastLine in lastOrderLines) {
      final product = master.products
          .where((candidate) => candidate.id == lastLine.productId)
          .firstOrNull;
      if (product == null) continue;
      updatedCart = addLine(
        cart: updatedCart,
        product: product,
        priceList: priceList,
        uomCode: lastLine.uomCode,
        qty: lastLine.qty,
      );
    }
    return updatedCart;
  }

  static CartLine _newLine(
    Product product,
    PriceList priceList,
    Uom uom,
    double qty,
  ) {
    return CartLine(
      productId: product.id,
      uomCode: uom.code,
      qty: qty,
      unitPrice: priceList.priceOf(product.id) * uom.factorToBase,
      discountPct: 0,
      vatRate: product.vatRate,
      factorToBase: uom.factorToBase,
    );
  }
}
