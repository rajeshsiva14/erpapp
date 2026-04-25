import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../models/buyer_model.dart';
import '../models/style_model.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // ── Buyers ──────────────────────────────────────────────────────────────────
  List<BuyerModel> _buyers = [];

  List<BuyerModel> get buyers => List.unmodifiable(_buyers);

  Future<void> loadBuyers() async {
    try {
      final snapshot = await _firestore.collection('buyers').get();
      _buyers = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return BuyerModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading buyers: $e');
    }
  }

  Future<void> addBuyer(BuyerModel buyer) async {
    try {
      final docRef = await _firestore.collection('buyers').add(buyer.toMap());
      buyer = buyer.copyWith(id: docRef.id);
      _buyers.add(buyer);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding buyer: $e');
    }
  }

  Future<void> updateBuyer(BuyerModel updated) async {
    try {
      await _firestore
          .collection('buyers')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _buyers.indexWhere((b) => b.id == updated.id);
      if (idx != -1) {
        _buyers[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating buyer: $e');
    }
  }

  Future<void> deleteBuyer(String id) async {
    try {
      await _firestore.collection('buyers').doc(id).delete();
      _buyers.removeWhere((b) => b.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting buyer: $e');
    }
  }

  BuyerModel? getBuyer(String id) =>
      _buyers.where((b) => b.id == id).firstOrNull;

  // ── Orders ──────────────────────────────────────────────────────────────────
  List<OrderModel> _orders = [];

  Future<void> loadOrders() async {
    try {
      final snapshot = await _firestore.collection('orders').get();
      _orders = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return OrderModel.fromMap(data);
          })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading orders: $e');
    }
  }

  List<OrderModel> get orders => List.unmodifiable(_orders);

  List<OrderModel> get filteredOrders {
    if (_statusFilter == null && _searchQuery.isEmpty) return orders;
    return _orders.where((o) {
      final matchStatus = _statusFilter == null || o.status == _statusFilter;
      final matchSearch =
          _searchQuery.isEmpty ||
          o.orderNo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          o.buyerName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchStatus && matchSearch;
    }).toList();
  }

  String? _statusFilter;
  String _searchQuery = '';

  String? get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;

  void setStatusFilter(String? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  // Stats
  int get totalOrders => _orders.length;
  int get plannedOrders => _orders.where((o) => o.status == 'planned').length;
  int get inProductionOrders =>
      _orders.where((o) => o.status == 'in_production').length;
  int get completedOrders =>
      _orders.where((o) => o.status == 'completed').length;
  int get dispatchedOrders =>
      _orders.where((o) => o.status == 'dispatched').length;
  int get totalQty => _orders.fold(0, (s, o) => s + o.totalQty);

  Future<void> addOrder(OrderModel order) async {
    try {
      final docRef = await _firestore.collection('orders').add(order.toMap());
      order = order.copyWith(id: docRef.id);
      _orders.add(order);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding order: $e');
    }
  }

  Future<void> updateOrder(OrderModel updated) async {
    try {
      await _firestore
          .collection('orders')
          .doc(updated.id)
          .update(updated.toMap());
      final idx = _orders.indexWhere((o) => o.id == updated.id);
      if (idx != -1) {
        _orders[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating order: $e');
    }
  }

  Future<void> deleteOrder(String id) async {
    try {
      await _firestore.collection('orders').doc(id).delete();
      _orders.removeWhere((o) => o.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting order: $e');
    }
  }

  OrderModel? getOrder(String id) =>
      _orders.where((o) => o.id == id).firstOrNull;

  String generateOrderNo() {
    final count = _orders.length + 1;
    return 'ORD-${count.toString().padLeft(3, '0')}';
  }

  String newId() => _uuid.v4();
}
