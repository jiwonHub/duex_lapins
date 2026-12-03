import 'dart:convert';

import 'package:deux_lapins/features/cart/domain/models/guest_cart_line.dart';
import 'package:deux_lapins/features/cart/domain/repositories/guest_cart_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesGuestCartRepository implements GuestCartRepository {
  SharedPreferencesGuestCartRepository(this._prefs);

  static const _key = 'deux_lapins.guest_cart.v1';
  final SharedPreferencesAsync _prefs;

  @override
  Future<List<GuestCartLine>> load() async {
    final raw = await _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('임시 장바구니 형식이 잘못되었습니다.');
    }

    return List<GuestCartLine>.unmodifiable(decoded.map((value) {
      final row = Map<String, dynamic>.from(value as Map);
      return GuestCartLine(
        productId: row['productId'].toString(),
        variantId: row['variantId'].toString(),
        quantity: (row['quantity'] as num).toInt(),
      );
    }));
  }

  @override
  Future<void> save(List<GuestCartLine> lines) async {
    if (lines.length > 50 ||
        lines.any((line) => line.quantity < 1 || line.quantity > 999)) {
      throw StateError('장바구니는 최대 50개 옵션, 옵션당 999개까지 담을 수 있습니다.');
    }

    if (lines.isEmpty) {
      await _prefs.remove(_key);
      return;
    }

    await _prefs.setString(_key, jsonEncode([
      for (final line in lines)
        {
          'productId': line.productId,
          'variantId': line.variantId,
          'quantity': line.quantity,
        },
    ]));
  }
}