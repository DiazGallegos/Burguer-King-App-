import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:burgerking/features/menu/services/menu_service.dart';
import 'package:burgerking/shared/models/product_model.dart';

class MenuProvider extends ChangeNotifier {
  final MenuService _menuService = MenuService();

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<ProductModel> _featuredProducts = [];
  String _selectedCategory = 'all';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  // ── Getters ────────────────────────────────────────────────────────
  List<ProductModel> get products => _filteredProducts;
  List<ProductModel> get featuredProducts => _featuredProducts;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ── Categories ─────────────────────────────────────────────────────
  static List<Map<String, dynamic>> categories = [
    {'id': 'all', 'name': 'Todos', 'icon': Icons.restaurant_menu},
    {'id': 'burgers', 'name': 'Hamburguesas', 'icon': Icons.lunch_dining},
    {'id': 'sides', 'name': 'Complementos', 'icon': Icons.fastfood},
    {'id': 'drinks', 'name': 'Bebidas', 'icon': Icons.local_drink},
    {'id': 'desserts', 'name': 'Postres', 'icon': Icons.icecream},
    {'id': 'combos', 'name': 'Combos', 'icon': Icons.set_meal},
  ];

  // Default fallback static categories (to reset/recreate if empty)
  static final List<Map<String, dynamic>> defaultCategories = [
    {'id': 'all', 'name': 'Todos', 'icon': Icons.restaurant_menu},
    {'id': 'burgers', 'name': 'Hamburguesas', 'icon': Icons.lunch_dining},
    {'id': 'sides', 'name': 'Complementos', 'icon': Icons.fastfood},
    {'id': 'drinks', 'name': 'Bebidas', 'icon': Icons.local_drink},
    {'id': 'desserts', 'name': 'Postres', 'icon': Icons.icecream},
    {'id': 'combos', 'name': 'Combos', 'icon': Icons.set_meal},
  ];

  // ── Load Products ──────────────────────────────────────────────────
  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await loadCategories();
      _allProducts = await _menuService.getProducts();

      // If Firestore is empty but Firebase is initialized, try to auto-seed on the fly
      if (_allProducts.isEmpty && Firebase.apps.isNotEmpty) {
        try {
          debugPrint('Firestore database is empty. Auto-seeding initial products...');
          await _menuService.seedProducts();
          _allProducts = await _menuService.getProducts();
          debugPrint('Auto-seeded and reloaded Firestore products successfully.');
        } catch (se) {
          debugPrint('Failed to auto-seed Firestore products on catalog load: $se');
        }
      }

      if (_allProducts.isEmpty) {
        // Fallback to sample data if Firestore is empty or not configured
        _allProducts = MenuService.sampleProducts;
      }
      _featuredProducts =
          _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
    } catch (e) {
      // If Firebase not configured, use sample data
      _allProducts = MenuService.sampleProducts;
      _featuredProducts =
          _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Filter by Category ─────────────────────────────────────────────
  void selectCategory(String categoryId) {
    _selectedCategory = categoryId;
    _applyFilters();
    notifyListeners();
  }

  // ── Search ─────────────────────────────────────────────────────────
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // ── Get product by ID ──────────────────────────────────────────────
  ProductModel? getProductById(String id) {
    try {
      return _allProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Get products by category ───────────────────────────────────────
  List<ProductModel> getProductsByCategory(String category) {
    return _allProducts.where((p) => p.category == category).toList();
  }

  // ── Seed Products (dev only) ───────────────────────────────────────
  Future<void> seedProducts() async {
    try {
      await _menuService.seedProducts();
      await loadProducts();
    } catch (e) {
      _errorMessage = 'Error al sembrar productos: $e';
      notifyListeners();
    }
  }

  // ── Add Product (Admin) ──────────────────────────────────────────
  Future<bool> addProduct(ProductModel product) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newId = await _menuService.addProduct(product);
      final addedProduct = product.copyWith(id: newId);
      _allProducts.add(addedProduct);
      _featuredProducts = _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al agregar producto: $e';
      // Local fallback anyway
      final localId = 'local_prod_${DateTime.now().millisecondsSinceEpoch}';
      final addedProduct = product.copyWith(id: localId);
      _allProducts.add(addedProduct);
      _featuredProducts = _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  // ── Update Product (Admin) ───────────────────────────────────────
  Future<bool> updateProduct(ProductModel product) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _menuService.updateProduct(product);
      final index = _allProducts.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _allProducts[index] = product;
      }
      _featuredProducts = _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al actualizar producto: $e';
      // Local fallback
      final index = _allProducts.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _allProducts[index] = product;
      }
      _featuredProducts = _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  // ── Delete Product (Admin) ───────────────────────────────────────
  Future<bool> deleteProduct(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _menuService.deleteProduct(id);
      _allProducts.removeWhere((p) => p.id == id);
      _featuredProducts = _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al eliminar producto: $e';
      // Local fallback
      _allProducts.removeWhere((p) => p.id == id);
      _featuredProducts = _allProducts.where((p) => p.isFeatured).toList();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  // ── Category Admin operations ──────────────────────────────────────
  Future<void> loadCategories() async {
    try {
      final list = await _menuService.getCategories();
      if (list.isNotEmpty) {
        // Keep the 'all' option always first
        final List<Map<String, dynamic>> newList = [
          {'id': 'all', 'name': 'Todos', 'icon': Icons.restaurant_menu}
        ];
        for (final item in list) {
          if (item['id'] != 'all') {
            final iconCode = item['iconCode'] as int? ?? Icons.fastfood.codePoint;
            newList.add({
              'id': item['id'],
              'name': item['name'],
              'icon': IconData(iconCode, fontFamily: 'MaterialIcons'),
            });
          }
        }
        categories = newList;
      } else {
        categories = List.from(defaultCategories);
      }
    } catch (e) {
      debugPrint('MenuProvider.loadCategories error: $e');
      categories = List.from(defaultCategories);
    }
  }

  Future<bool> addCategory(String id, String name, int iconCode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _menuService.addCategory(id, name, iconCode);
      
      // Update locally
      categories.add({
        'id': id,
        'name': name,
        'icon': IconData(iconCode, fontFamily: 'MaterialIcons'),
      });
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al agregar categoría: $e';
      
      // Local fallback
      categories.add({
        'id': id,
        'name': name,
        'icon': IconData(iconCode, fontFamily: 'MaterialIcons'),
      });
      
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  Future<bool> updateCategory(String id, String name, int iconCode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _menuService.updateCategory(id, name, iconCode);
      
      // Update locally
      final idx = categories.indexWhere((c) => c['id'] == id);
      if (idx != -1) {
        categories[idx] = {
          'id': id,
          'name': name,
          'icon': IconData(iconCode, fontFamily: 'MaterialIcons'),
        };
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al actualizar categoría: $e';
      
      // Local fallback
      final idx = categories.indexWhere((c) => c['id'] == id);
      if (idx != -1) {
        categories[idx] = {
          'id': id,
          'name': name,
          'icon': IconData(iconCode, fontFamily: 'MaterialIcons'),
        };
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  Future<bool> deleteCategory(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _menuService.deleteCategory(id);
      
      // Update locally
      categories.removeWhere((c) => c['id'] == id);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al eliminar categoría: $e';
      
      // Local fallback
      categories.removeWhere((c) => c['id'] == id);
      
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  // ── Internal ───────────────────────────────────────────────────────
  void _applyFilters() {
    _filteredProducts = _allProducts;

    // Category filter
    if (_selectedCategory != 'all') {
      _filteredProducts = _filteredProducts
          .where((p) => p.category == _selectedCategory)
          .toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      _filteredProducts = _filteredProducts
          .where((p) =>
              p.name.toLowerCase().contains(query) ||
              p.description.toLowerCase().contains(query))
          .toList();
    }
  }
}
