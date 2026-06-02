import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:burgerking/shared/models/order_model.dart';
import 'package:burgerking/shared/models/cart_item_model.dart';

class OrdersService {
  FirebaseFirestore get _firestore {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase no está configurado para esta plataforma.');
    }
    return FirebaseFirestore.instance;
  }
  final String _collection = 'orders';

  /// Create a new order
  Future<OrderModel> createOrder({
    required String userId,
    required List<CartItemModel> items,
    required double subtotal,
    required double tax,
    required double total,
    required String paymentMethod,
    required String address,
    required String phone,
  }) async {
    final order = OrderModel(
      id: '',
      userId: userId,
      items: items,
      subtotal: subtotal,
      tax: tax,
      total: total,
      status: 'pending',
      createdAt: DateTime.now(),
      paymentMethod: paymentMethod,
      address: address,
      phone: phone,
    );

    final docRef = await _firestore
        .collection(_collection)
        .add(order.toFirestore());

    return order.copyWith(id: docRef.id);
  }

  /// Get order history for a user (newest first)
  Future<List<OrderModel>> getOrderHistory(String userId) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => OrderModel.fromFirestore(doc))
        .toList();
  }

  /// Get a single order by ID
  Future<OrderModel?> getOrder(String orderId) async {
    final doc = await _firestore.collection(_collection).doc(orderId).get();
    if (doc.exists) {
      return OrderModel.fromFirestore(doc);
    }
    return null;
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    if (Firebase.apps.isEmpty) return;
    await _firestore
        .collection(_collection)
        .doc(orderId)
        .update({'status': status});
  }

  /// Get all orders (for admin)
  Future<List<OrderModel>> getAllOrders() async {
    if (Firebase.apps.isEmpty) return [];
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => OrderModel.fromFirestore(doc))
        .toList();
  }

  /// Delete an order
  Future<void> deleteOrder(String orderId) async {
    if (Firebase.apps.isEmpty) return;
    await _firestore.collection(_collection).doc(orderId).delete();
  }

  /// Get active payment methods from Firestore with local fallback
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    if (Firebase.apps.isEmpty) {
      return _localPaymentMethodsFallback();
    }
    try {
      final snapshot = await _firestore
          .collection('payment_methods')
          .where('isActive', isEqualTo: true)
          .get();
      if (snapshot.docs.isEmpty) {
        return _localPaymentMethodsFallback();
      }
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      // Local fallback on permission denied or other errors
      return _localPaymentMethodsFallback();
    }
  }

  List<Map<String, dynamic>> _localPaymentMethodsFallback() {
    return [
      {
        'id': 'efectivo',
        'name': 'Pago en efectivo',
        'iconName': 'money',
        'description': 'Paga al recibir tu pedido',
        'isActive': true,
      },
      {
        'id': 'tarjeta_credito',
        'name': 'Tarjeta de Crédito',
        'iconName': 'credit_card',
        'description': 'Visa, Mastercard, American Express',
        'isActive': true,
      },
      {
        'id': 'tarjeta_debito',
        'name': 'Tarjeta de Débito',
        'iconName': 'credit_card',
        'description': 'Tarjeta de nómina o de ahorros',
        'isActive': true,
      },
      {
        'id': 'mercado_pago',
        'name': 'Mercado Pago',
        'iconName': 'account_balance_wallet',
        'description': 'Paga con tu cuenta o tarjeta Mercado Pago',
        'isActive': true,
      },
    ];
  }
}
