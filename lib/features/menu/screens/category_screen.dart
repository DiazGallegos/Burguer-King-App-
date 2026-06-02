import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_routes.dart';
import 'package:burgerking/core/utils/helpers.dart';
import 'package:burgerking/features/menu/providers/menu_provider.dart';
import 'package:burgerking/features/cart/providers/cart_provider.dart';
import 'package:burgerking/shared/widgets/bk_product_card.dart';

class CategoryScreen extends StatelessWidget {
  final String categoryId;

  const CategoryScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final products = menu.getProductsByCategory(categoryId);

    final categoryName = MenuProvider.categories
        .firstWhere(
          (c) => c['id'] == categoryId,
          orElse: () => <String, dynamic>{'name': 'Categoría'},
        )['name'] as String;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        title: Text(categoryName),
      ),
      body: products.isEmpty
          ? Center(
              child: Text(
                'No hay productos en esta categoría.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.68,
              ),
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return BkProductCard(
                  product: p,
                  onTap: () => context.push(AppRoutes.productPath(p.id)),
                  onAddToCart: () {
                    context.read<CartProvider>().addProduct(p);
                    Helpers.showSnackBar(
                      context,
                      '${p.name} agregado al carrito',
                    );
                  },
                );
              },
            ),
    );
  }
}
