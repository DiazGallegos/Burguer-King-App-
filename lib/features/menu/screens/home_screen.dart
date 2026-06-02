import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:burgerking/core/constants/app_colors.dart';
import 'package:burgerking/core/constants/app_strings.dart';
import 'package:burgerking/core/constants/app_routes.dart';
import 'package:burgerking/core/utils/formatters.dart';
import 'package:burgerking/core/utils/helpers.dart';
import 'package:burgerking/features/menu/providers/menu_provider.dart';
import 'package:burgerking/features/cart/providers/cart_provider.dart';
import 'package:burgerking/shared/models/product_model.dart';
import 'package:burgerking/shared/widgets/bk_product_card.dart';
import 'package:burgerking/shared/widgets/bk_loading.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final menu = context.watch<MenuProvider>();

    return Scaffold(
      body: SafeArea(
        child: menu.isLoading && menu.products.isEmpty
            ? const BkLoading(message: 'Cargando menú...')
            : CustomScrollView(
                slivers: [
                  // ── Header ─────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.lunch_dining,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.appName,
                                      style: theme.textTheme.headlineMedium,
                                    ),
                                    Text(
                                      AppStrings.appTagline,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // ── Search ───────────────────────────
                          TextField(
                            controller: _searchCtrl,
                            onChanged: (q) => menu.search(q),
                            decoration: InputDecoration(
                              hintText: AppStrings.searchHint,
                              prefixIcon: const Icon(Icons.search, size: 22),
                              suffixIcon: _searchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close, size: 20),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        menu.search('');
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Categories ──────────────────────────────────
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 56,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        scrollDirection: Axis.horizontal,
                        itemCount: MenuProvider.categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final cat = MenuProvider.categories[i];
                          final isSelected =
                              menu.selectedCategory == cat['id'];
                          return ChoiceChip(
                            avatar: Icon(
                              cat['icon'] as IconData,
                              size: 16,
                              color: isSelected
                                  ? Colors.white
                                  : theme.textTheme.bodyMedium?.color,
                            ),
                            label: Text(cat['name'] as String),
                            selected: isSelected,
                            onSelected: (_) =>
                                menu.selectCategory(cat['id'] as String),
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color:
                                  isSelected ? Colors.white : null,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // ── Featured (only when showing all) ────────────
                  if (menu.selectedCategory == 'all' &&
                      menu.searchQuery.isEmpty &&
                      menu.featuredProducts.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        child: Text(
                          '🔥 ${AppStrings.featured}',
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 230,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: menu.featuredProducts.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 16),
                          itemBuilder: (_, i) {
                            final p = menu.featuredProducts[i];
                            return SizedBox(
                              width: 180,
                              child: _FeaturedCard(
                                product: p,
                                onTap: () => context
                                    .push(AppRoutes.productPath(p.id)),
                                onAddToCart: () {
                                  context.read<CartProvider>().addProduct(p);
                                  Helpers.showSnackBar(
                                    context,
                                    '${p.name} agregado al carrito',
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],

                  // ── All Products Grid ───────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Text(
                        menu.selectedCategory == 'all'
                            ? AppStrings.menu
                            : MenuProvider.categories
                                .firstWhere((c) =>
                                    c['id'] == menu.selectedCategory)['name']
                                as String,
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                  ),

                  if (menu.products.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: Text(AppStrings.noProducts),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.68,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, i) {
                            final p = menu.products[i];
                            return BkProductCard(
                              product: p,
                              onTap: () => context
                                  .push(AppRoutes.productPath(p.id)),
                              onAddToCart: () {
                                context.read<CartProvider>().addProduct(p);
                                Helpers.showSnackBar(
                                  context,
                                  '${p.name} agregado al carrito',
                                );
                              },
                            );
                          },
                          childCount: menu.products.length,
                        ),
                      ),
                    ),

                  // Bottom padding
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 24),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}

/// Featured product card with larger image and gradient overlay
class _FeaturedCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;

  const _FeaturedCard({
    required this.product,
    this.onTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: product.imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => Shimmer.fromColors(
                  baseColor: AppColors.shimmerBase,
                  highlightColor: AppColors.shimmerHighlight,
                  child: Container(color: AppColors.shimmerBase),
                ),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.shimmerBase,
                  child: const Icon(Icons.fastfood, size: 40),
                ),
              ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
              // Content
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          Formatters.currency(product.price),
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        GestureDetector(
                          onTap: onAddToCart,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
