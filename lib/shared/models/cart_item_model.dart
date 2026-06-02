import 'package:equatable/equatable.dart';

class CartItemModel extends Equatable {
  final String productId;
  final String productName;
  final double productPrice;
  final String productImageUrl;
  final int quantity;

  const CartItemModel({
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.productImageUrl,
    this.quantity = 1,
  });

  double get totalPrice => productPrice * quantity;

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productPrice: (map['productPrice'] as num?)?.toDouble() ?? 0.0,
      productImageUrl: map['productImageUrl'] ?? '',
      quantity: map['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productPrice': productPrice,
      'productImageUrl': productImageUrl,
      'quantity': quantity,
    };
  }

  CartItemModel copyWith({
    String? productId,
    String? productName,
    double? productPrice,
    String? productImageUrl,
    int? quantity,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productPrice: productPrice ?? this.productPrice,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props =>
      [productId, productName, productPrice, productImageUrl, quantity];
}
