import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'cart_item_model.dart';

class OrderModel extends Equatable {
  final String id;
  final String userId;
  final List<CartItemModel> items;
  final double subtotal;
  final double tax;
  final double total;
  final String status; // 'pending', 'preparing', 'ready', 'delivered', 'cancelled'
  final DateTime createdAt;
  final String paymentMethod;
  final String address;
  final String phone;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    this.status = 'pending',
    required this.createdAt,
    required this.paymentMethod,
    required this.address,
    required this.phone,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final itemsList = (data['items'] as List<dynamic>?) ?? [];
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      items: itemsList
          .map((item) => CartItemModel.fromMap(item as Map<String, dynamic>))
          .toList(),
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
      tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
      total: (data['total'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] ?? 'pending',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paymentMethod: data['paymentMethod'] ?? 'Pago en efectivo',
      address: data['address'] ?? 'No especificada',
      phone: data['phone'] ?? 'No especificado',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'paymentMethod': paymentMethod,
      'address': address,
      'phone': phone,
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    List<CartItemModel>? items,
    double? subtotal,
    double? tax,
    double? total,
    String? status,
    DateTime? createdAt,
    String? paymentMethod,
    String? address,
    String? phone,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      address: address ?? this.address,
      phone: phone ?? this.phone,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        items,
        subtotal,
        tax,
        total,
        status,
        createdAt,
        paymentMethod,
        address,
        phone,
      ];
}
