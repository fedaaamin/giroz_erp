import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the draft cart on disk so it survives an app restart.
class TrackerCartStorage {
  const TrackerCartStorage(this._preferences);

  static const String _draftCartKey = 'draft_cart';

  final SharedPreferences _preferences;

  Future<void> save(Cart cart) async {
    if (cart.lines.isEmpty) {
      await _preferences.remove(_draftCartKey);
      return;
    }
    await _preferences.setString(_draftCartKey, jsonEncode(cart.toJson()));
  }

  /// Returns the saved cart, or null when nothing usable is stored.
  Cart? load() {
    final raw = _preferences.getString(_draftCartKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final cart = Cart.fromJson(decoded);
      return cart.lines.isEmpty ? null : cart;
    } on FormatException catch (error) {
      debugPrint('Tracker draft cart is corrupt: $error');
      return null;
    }
  }

  Future<void> clear() => _preferences.remove(_draftCartKey);
}
