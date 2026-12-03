import 'package:deux_lapins/features/cart/domain/models/guest_cart_line.dart';

abstract class GuestCartRepository {
  Future<List<GuestCartLine>> load();
  Future<void> save(List<GuestCartLine> lines);
}