import '../models/order_model.dart';
import '../models/buyer_model.dart';

/// Service layer for Orders – currently uses in-memory data.
/// Replace method bodies with Firestore calls to go live.
class OrderService {
  // ── Buyers ────────────────────────────────────────────────────────────────
  Future<List<BuyerModel>> getBuyers() async => [];
  Future<void> addBuyer(BuyerModel b) async {}
  Future<void> updateBuyer(BuyerModel b) async {}
  Future<void> deleteBuyer(String id) async {}

  // ── Orders ────────────────────────────────────────────────────────────────
  Future<List<OrderModel>> getOrders() async => [];
  Future<void> addOrder(OrderModel o) async {}
  Future<void> updateOrder(OrderModel o) async {}
  Future<void> deleteOrder(String id) async {}
  Future<OrderModel?> getOrderById(String id) async => null;
}
