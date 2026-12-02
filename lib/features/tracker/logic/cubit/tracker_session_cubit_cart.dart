part of 'tracker_session_cubit.dart';

// Draft cart edits. Every change re-quotes on the server and persists.

mixin TrackerSessionCart on Cubit<TrackerSessionState>, TrackerSessionCore {
  void setCart(Cart cart) {
    emit(state.copyWith(cart: cart));
    unawaited(quoteCart());
  }

  void addLine(
    Product product,
    PriceList priceList, {
    String? uomCode,
    double qty = 1,
  }) {
    setCart(
      TrackerCartEditor.addLine(
        cart: state.cart,
        product: product,
        priceList: priceList,
        uomCode: uomCode,
        qty: qty,
      ),
    );
  }

  void updateLine(int index, CartLine line) {
    setCart(TrackerCartEditor.replaceLine(state.cart, index, line));
  }

  void removeLine(int index) {
    setCart(TrackerCartEditor.removeLine(state.cart, index));
  }

  Future<void> fillLastOrder() async {
    final customerId = state.cart.customerId;
    final master = state.master;
    if (customerId == null || master == null) return;
    try {
      final lastOrderLines = await _repository.lastOrderLines(customerId);
      setCart(
        TrackerCartEditor.addLastOrderLines(
          cart: state.cart,
          lastOrderLines: lastOrderLines,
          master: master,
        ),
      );
    } on TrackerFailure catch (failure) {
      _reportError(failure.message);
    }
  }

  /// Asks the server for discounts/promos, then saves the draft.
  Future<void> quoteCart() async {
    final customerId = state.cart.customerId;
    if (customerId != null) await _applyServerQuote(customerId);
    await _cartStorage.save(state.cart);
  }

  Future<void> _applyServerQuote(String customerId) async {
    try {
      final quoted = await _repository.quoteCart(state.cart, customerId);
      if (!isClosed) emit(state.copyWith(cart: quoted));
    } on TrackerFailure catch (failure) {
      debugPrint('Tracker cart quote failed: ${failure.message}');
    }
  }
}
