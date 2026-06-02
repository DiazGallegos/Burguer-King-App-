import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:burgerking/shared/models/product_model.dart';

class MenuService {
  FirebaseFirestore get _firestore {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase no está configurado para esta plataforma.');
    }
    return FirebaseFirestore.instance;
  }
  final String _collection = 'products';

  /// Get all active products
  Future<List<ProductModel>> getProducts() async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
  }

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
  }

  /// Get featured products
  Future<List<ProductModel>> getFeaturedProducts() async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('isFeatured', isEqualTo: true)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();
  }

  /// Get a single product by ID
  Future<ProductModel?> getProduct(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return ProductModel.fromFirestore(doc);
    }
    return null;
  }

  /// Add a new product to Firestore
  Future<String> addProduct(ProductModel product) async {
    if (Firebase.apps.isEmpty) {
      return 'local_prod_${DateTime.now().millisecondsSinceEpoch}';
    }
    final docRef = _firestore.collection(_collection).doc();
    await docRef.set(product.copyWith(id: docRef.id).toFirestore());
    return docRef.id;
  }

  /// Update a product in Firestore
  Future<void> updateProduct(ProductModel product) async {
    if (Firebase.apps.isEmpty) return;
    await _firestore.collection(_collection).doc(product.id).update(product.toFirestore());
  }

  /// Delete a product from Firestore
  Future<void> deleteProduct(String id) async {
    if (Firebase.apps.isEmpty) return;
    await _firestore.collection(_collection).doc(id).delete();
  }

  /// Seed initial products (for development only)
  Future<void> seedProducts() async {
    final batch = _firestore.batch();
    for (final product in _sampleProducts) {
      final ref = _firestore.collection(_collection).doc();
      batch.set(ref, product.toFirestore());
    }
    await batch.commit();
  }

  // ── Sample Products ───────────────────────────────────────────────
  static final List<ProductModel> _sampleProducts = [
    // 🍔 Burgers
    const ProductModel(
      id: '',
      name: 'Whopper',
      description:
          'Nuestra hamburguesa insignia: carne a la parrilla, lechuga, tomate, cebolla, pepinillos, ketchup y mayonesa en un pan con semillas de ajonjolí.',
      price: 109.00,
      category: 'burgers',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      isFeatured: true,
      calories: 657,
    ),
    const ProductModel(
      id: '',
      name: 'Big King',
      description:
          'Dos carnes a la parrilla, salsa especial, lechuga, queso americano, pepinillos y cebolla.',
      price: 129.00,
      category: 'burgers',
      imageUrl: 'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=400',
      isFeatured: true,
      calories: 510,
    ),
    const ProductModel(
      id: '',
      name: 'Whopper con Queso',
      description:
          'El clásico Whopper con una rebanada extra de queso americano derretido.',
      price: 119.00,
      category: 'burgers',
      imageUrl: 'https://images.unsplash.com/photo-1572802419224-296b0aeee15d?w=400',
      isFeatured: false,
      calories: 710,
    ),
    const ProductModel(
      id: '',
      name: 'Stacker Doble',
      description:
          'Doble carne a la parrilla con tocino, queso y salsa BBQ. Para los más hambrientos.',
      price: 149.00,
      category: 'burgers',
      imageUrl: 'https://images.unsplash.com/photo-1586190848861-99aa4a171e90?w=400',
      isFeatured: true,
      calories: 820,
    ),
    const ProductModel(
      id: '',
      name: 'Hamburguesa de Pollo',
      description:
          'Pechuga de pollo empanizada con lechuga y mayonesa en pan suave.',
      price: 89.00,
      category: 'burgers',
      imageUrl: 'https://images.unsplash.com/photo-1606755962773-d324e0a13086?w=400',
      calories: 450,
    ),

    // 🍟 Sides
    const ProductModel(
      id: '',
      name: 'Papas Medianas',
      description: 'Papas fritas doradas y crujientes, con sal perfecta.',
      price: 45.00,
      category: 'sides',
      imageUrl: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=400',
      calories: 380,
    ),
    const ProductModel(
      id: '',
      name: 'Papas Grandes',
      description: 'Porción grande de nuestras papas fritas clásicas.',
      price: 55.00,
      category: 'sides',
      imageUrl: 'https://images.unsplash.com/photo-1630384060421-cb20d0e0649d?w=400',
      calories: 500,
    ),
    const ProductModel(
      id: '',
      name: 'Aros de Cebolla',
      description:
          'Aros de cebolla crujientes y dorados. El complemento perfecto.',
      price: 49.00,
      category: 'sides',
      imageUrl: 'https://images.unsplash.com/photo-1639024471283-03518883512d?w=400',
      calories: 410,
    ),
    const ProductModel(
      id: '',
      name: 'Nuggets x6',
      description: 'Seis nuggets de pollo crujientes con salsa a elegir.',
      price: 59.00,
      category: 'sides',
      imageUrl: 'https://images.unsplash.com/photo-1562967914-608f82629710?w=400',
      calories: 270,
    ),

    // 🥤 Drinks
    const ProductModel(
      id: '',
      name: 'Coca-Cola Mediana',
      description: 'Refresco Coca-Cola bien fría, 500ml.',
      price: 35.00,
      category: 'drinks',
      imageUrl: 'https://images.unsplash.com/photo-1554866585-cd94860890b7?w=400',
      calories: 200,
    ),
    const ProductModel(
      id: '',
      name: 'Sprite Mediana',
      description: 'Refresco Sprite, refrescante sabor limón, 500ml.',
      price: 35.00,
      category: 'drinks',
      imageUrl: 'https://images.unsplash.com/photo-1625772299848-391b6a87d7b3?w=400',
      calories: 190,
    ),
    const ProductModel(
      id: '',
      name: 'Malteada Chocolate',
      description:
          'Malteada cremosa de chocolate con crema batida. Un postre líquido.',
      price: 65.00,
      category: 'drinks',
      imageUrl: 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=400',
      isFeatured: true,
      calories: 580,
    ),
    const ProductModel(
      id: '',
      name: 'Malteada Fresa',
      description: 'Malteada de fresa con crema batida. Dulce y refrescante.',
      price: 65.00,
      category: 'drinks',
      imageUrl: 'https://images.unsplash.com/photo-1579954115545-a95591f28bfc?w=400',
      calories: 560,
    ),

    // 🍦 Desserts
    const ProductModel(
      id: '',
      name: 'Sundae Chocolate',
      description: 'Helado de vainilla con salsa de chocolate.',
      price: 39.00,
      category: 'desserts',
      imageUrl: 'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=400',
      calories: 280,
    ),
    const ProductModel(
      id: '',
      name: 'Sundae Caramelo',
      description: 'Helado de vainilla con salsa de caramelo.',
      price: 39.00,
      category: 'desserts',
      imageUrl: 'https://images.unsplash.com/photo-1590080875515-8a3a8dc5735e?w=400',
      calories: 290,
    ),
    const ProductModel(
      id: '',
      name: 'Cono de Helado',
      description: 'Cono crujiente con helado suave de vainilla.',
      price: 25.00,
      category: 'desserts',
      imageUrl: 'https://images.unsplash.com/photo-1497034825429-c343d7c6a68f?w=400',
      calories: 180,
    ),

    // 🎯 Combos
    const ProductModel(
      id: '',
      name: 'Combo Whopper',
      description:
          'Whopper + Papas medianas + Refresco mediano. El combo clásico.',
      price: 169.00,
      category: 'combos',
      imageUrl: 'https://images.unsplash.com/photo-1594212699903-ec8a3eca50f5?w=400',
      isFeatured: true,
      calories: 1237,
    ),
    const ProductModel(
      id: '',
      name: 'Combo Big King',
      description:
          'Big King + Papas medianas + Refresco mediano. Doble satisfacción.',
      price: 189.00,
      category: 'combos',
      imageUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=400',
      isFeatured: true,
      calories: 1090,
    ),
    const ProductModel(
      id: '',
      name: 'Combo Stacker',
      description:
          'Stacker Doble + Papas grandes + Refresco grande. Para el máximo apetito.',
      price: 219.00,
      category: 'combos',
      imageUrl: 'https://images.unsplash.com/photo-1561758033-d89a9ad46330?w=400',
      calories: 1520,
    ),
    const ProductModel(
      id: '',
      name: 'Combo Nuggets',
      description:
          'Nuggets x6 + Papas medianas + Refresco mediano. Perfecto para compartir.',
      price: 129.00,
      category: 'combos',
      imageUrl: 'https://images.unsplash.com/photo-1585325701956-60dd9c8553bc?w=400',
      calories: 850,
    ),
  ];

  /// Expose sample products for local/offline use
  static List<ProductModel> get sampleProducts {
    final list = <ProductModel>[];
    for (int i = 0; i < _sampleProducts.length; i++) {
      list.add(_sampleProducts[i].copyWith(id: 'local_prod_${i + 1}'));
    }
    return list;
  }

  /// Get dynamic categories from Firestore, falling back to static ones
  Future<List<Map<String, dynamic>>> getCategories() async {
    if (Firebase.apps.isNotEmpty) {
      try {
        final snapshot = await _firestore.collection('categories').get();
        if (snapshot.docs.isNotEmpty) {
          return snapshot.docs.map((doc) {
            return {
              'id': doc.id,
              'name': doc.data()['name'] ?? '',
              'iconCode': doc.data()['iconCode'] ?? 0,
            };
          }).toList();
        }
      } catch (e) {
        debugPrint('MenuService.getCategories Firestore error: $e');
      }
    }
    return []; // Empty indicates we fall back to local categories in the provider
  }

  /// Add a category
  Future<void> addCategory(String id, String name, int iconCode) async {
    if (Firebase.apps.isEmpty) return;
    await _firestore.collection('categories').doc(id).set({
      'name': name,
      'iconCode': iconCode,
    });
  }

  /// Update a category
  Future<void> updateCategory(String id, String name, int iconCode) async {
    if (Firebase.apps.isEmpty) return;
    await _firestore.collection('categories').doc(id).update({
      'name': name,
      'iconCode': iconCode,
    });
  }

  /// Delete a category
  Future<void> deleteCategory(String id) async {
    if (Firebase.apps.isEmpty) return;
    await _firestore.collection('categories').doc(id).delete();
  }
}
