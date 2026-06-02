import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_colors.dart';
import 'package:burgerking/core/constants/app_strings.dart';
import 'package:burgerking/core/utils/formatters.dart';
import 'package:burgerking/features/auth/providers/auth_provider.dart';
import 'package:burgerking/features/orders/providers/orders_provider.dart';
import 'package:burgerking/shared/widgets/bk_loading.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        context.read<OrdersProvider>().loadOrders(auth.user!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orders = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.orderHistory),
      ),
      body: orders.isLoading
          ? const BkLoading(message: 'Cargando pedidos...')
          : orders.orders.isEmpty
              ? _buildEmptyState(theme)
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: orders.orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final order = orders.orders[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: order id + status
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pedido #${order.id.substring(0, order.id.length > 6 ? 6 : order.id.length).toUpperCase()}',
                                  style: theme.textTheme.titleMedium,
                                ),
                                _StatusBadge(status: order.status),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Date
                            Text(
                              Formatters.dateTime(order.createdAt),
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),

                            // Items summary
                            ...order.items.take(3).map((item) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    children: [
                                      Text(
                                        '${item.quantity}x',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.productName,
                                          style: theme.textTheme.bodyMedium,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        Formatters.currency(item.totalPrice),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                )),
                            if (order.items.length > 3)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '+${order.items.length - 3} más...',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),

                            const Divider(height: 20),

                            // Address & Payment details
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 16, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    order.address,
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.credit_card_outlined,
                                    size: 16, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Text(
                                  order.paymentMethod,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),

                            const Divider(height: 20),

                            // Total
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppStrings.total,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  Formatters.currency(order.total),
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.noOrders,
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case 'pending':
        bgColor = AppColors.warningLight;
        textColor = AppColors.warning;
        label = AppStrings.pending;
      case 'preparing':
        bgColor = AppColors.infoLight;
        textColor = AppColors.info;
        label = AppStrings.preparing;
      case 'ready':
        bgColor = AppColors.successLight;
        textColor = AppColors.success;
        label = AppStrings.ready;
      case 'delivered':
        bgColor = AppColors.successLight;
        textColor = AppColors.success;
        label = AppStrings.delivered;
      case 'cancelled':
        bgColor = AppColors.errorLight;
        textColor = AppColors.error;
        label = AppStrings.cancelled;
      default:
        bgColor = AppColors.warningLight;
        textColor = AppColors.warning;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
