import 'package:flutter/material.dart';
import 'package:burgerking/features/orders/services/orders_service.dart';
import 'package:burgerking/shared/models/order_model.dart';
import 'package:burgerking/shared/models/cart_item_model.dart';

class OrdersProvider extends ChangeNotifier {
  final OrdersService _ordersService = OrdersService();

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;
  OrderModel? _lastOrder;

  // ── Getters ────────────────────────────────────────────────────────
  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  OrderModel? get lastOrder => _lastOrder;

  // ── Place Order ────────────────────────────────────────────────────
  Future<OrderModel?> placeOrder({
    required String userId,
    required List<CartItemModel> items,
    required double subtotal,
    required double tax,
    required double total,
    required String paymentMethod,
    required String address,
    required String phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final order = await _ordersService.createOrder(
        userId: userId,
        items: items,
        subtotal: subtotal,
        tax: tax,
        total: total,
        paymentMethod: paymentMethod,
        address: address,
        phone: phone,
      );
      _lastOrder = order;
      _orders.insert(0, order);
      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _errorMessage = 'Error al crear el pedido: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ── Load Order History ─────────────────────────────────────────────
  Future<void> loadOrders(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    _orders = [];
    notifyListeners();

    try {
      _orders = await _ordersService.getOrderHistory(userId);
    } catch (e) {
      _errorMessage = 'Error al cargar pedidos: $e';
      _orders = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearLastOrder() {
    _lastOrder = null;
    notifyListeners();
  }

  void clearState() {
    _orders = [];
    _isLoading = false;
    _errorMessage = null;
    _lastOrder = null;
    _allAdminOrders = [];
    notifyListeners();
  }

  // ── Admin operations ───────────────────────────────────────────────
  List<OrderModel> _allAdminOrders = [];
  List<OrderModel> get allAdminOrders => _allAdminOrders;

  Future<void> loadAllOrdersAdmin() async {
    _isLoading = true;
    _errorMessage = null;
    _allAdminOrders = [];
    notifyListeners();

    try {
      _allAdminOrders = await _ordersService.getAllOrders();
      if (_allAdminOrders.isEmpty) {
        // Fallback to current user orders if empty
        _allAdminOrders = List.from(_orders);
      }
    } catch (e) {
      _errorMessage = 'Error al cargar todos los pedidos: $e';
      _allAdminOrders = List.from(_orders);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateOrderStatusAdmin(String orderId, String newStatus) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ordersService.updateOrderStatus(orderId, newStatus);
      
      // Update locally in all lists
      final allIdx = _allAdminOrders.indexWhere((o) => o.id == orderId);
      if (allIdx != -1) {
        _allAdminOrders[allIdx] = _allAdminOrders[allIdx].copyWith(status: newStatus);
      }
      final userIdx = _orders.indexWhere((o) => o.id == orderId);
      if (userIdx != -1) {
        _orders[userIdx] = _orders[userIdx].copyWith(status: newStatus);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al actualizar estado del pedido: $e';
      
      // Local fallback
      final allIdx = _allAdminOrders.indexWhere((o) => o.id == orderId);
      if (allIdx != -1) {
        _allAdminOrders[allIdx] = _allAdminOrders[allIdx].copyWith(status: newStatus);
      }
      final userIdx = _orders.indexWhere((o) => o.id == orderId);
      if (userIdx != -1) {
        _orders[userIdx] = _orders[userIdx].copyWith(status: newStatus);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  Future<bool> deleteOrderAdmin(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ordersService.deleteOrder(orderId);
      _allAdminOrders.removeWhere((o) => o.id == orderId);
      _orders.removeWhere((o) => o.id == orderId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al eliminar pedido: $e';
      
      // Local fallback
      _allAdminOrders.removeWhere((o) => o.id == orderId);
      _orders.removeWhere((o) => o.id == orderId);
      
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }
}
