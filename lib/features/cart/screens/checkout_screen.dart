import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_colors.dart';
import 'package:burgerking/core/constants/app_strings.dart';
import 'package:burgerking/core/constants/app_routes.dart';
import 'package:burgerking/core/utils/formatters.dart';
import 'package:burgerking/core/utils/helpers.dart';
import 'package:burgerking/features/auth/providers/auth_provider.dart';
import 'package:burgerking/features/cart/providers/cart_provider.dart';
import 'package:burgerking/features/orders/providers/orders_provider.dart';
import 'package:burgerking/shared/widgets/bk_button.dart';
import 'package:burgerking/features/profile/providers/profile_provider.dart';
import 'package:burgerking/features/orders/services/orders_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _orderPlaced = false;
  List<Map<String, dynamic>> _paymentMethods = [];
  Map<String, dynamic>? _selectedPaymentMethod;
  bool _loadingPayments = true;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final methods = await OrdersService().getPaymentMethods();
      if (mounted) {
        setState(() {
          _paymentMethods = methods;
          final Map<String, dynamic> defaultMethod = methods.firstWhere(
            (m) => m['name'].toString().toLowerCase().contains('efectivo'),
            orElse: () => methods.isNotEmpty ? methods.first : <String, dynamic>{},
          );
          _selectedPaymentMethod = defaultMethod.isNotEmpty ? defaultMethod : null;
          _loadingPayments = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingPayments = false;
        });
      }
    }
  }

  void _showEditAddressDialog(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final phoneCtrl = TextEditingController(text: user.phone ?? '');
    final addressCtrl = TextEditingController(text: user.address ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Dirección y Teléfono de Envío'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Dirección de Entrega',
                      prefixIcon: Icon(Icons.location_on_outlined),
                      hintText: 'Calle, Número, Colonia, Ciudad',
                    ),
                    maxLines: 2,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ingresa tu dirección'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono de Contacto',
                      prefixIcon: Icon(Icons.phone_outlined),
                      hintText: 'Ej. 5512345678',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ingresa tu teléfono'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final profileProvider = context.read<ProfileProvider>();
                  final authProvider = context.read<AuthProvider>();
                  profileProvider.setProfile(authProvider.user);

                  final success = await profileProvider.updateProfile(
                    user.uid,
                    displayName: user.displayName,
                    phone: phoneCtrl.text.trim(),
                    address: addressCtrl.text.trim(),
                    photoUrl: user.photoUrl,
                  );

                  if (success) {
                    final updatedUser = user.copyWith(
                      phone: phoneCtrl.text.trim(),
                      address: addressCtrl.text.trim(),
                    );
                    authProvider.updateLocalUser(updatedUser);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Datos de envío actualizados correctamente')),
                      );
                    }
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(profileProvider.errorMessage ?? 'Error al actualizar datos de envío')),
                      );
                    }
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _showPaymentMethodSelector(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selecciona Método de Pago',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Elige cómo prefieres pagar tu pedido Burger King',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 16),
              if (_loadingPayments)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_paymentMethods.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No hay métodos de pago disponibles.'),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _paymentMethods.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final m = _paymentMethods[index];
                      final isSelected = _selectedPaymentMethod?['name'] == m['name'];
                      
                      IconData iconData;
                      switch (m['iconName']) {
                        case 'money':
                          iconData = Icons.attach_money;
                        case 'credit_card':
                          iconData = Icons.credit_card;
                        case 'account_balance_wallet':
                          iconData = Icons.account_balance_wallet;
                        default:
                          iconData = Icons.credit_card;
                      }

                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedPaymentMethod = m;
                          });
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.divider,
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: isSelected
                                ? AppColors.primary.withValues(alpha: 0.05)
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  iconData,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      m['name'],
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? AppColors.primary : null,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      m['description'] ?? '',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _placeOrder() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final orders = context.read<OrdersProvider>();

    if (auth.user == null) {
      Helpers.showSnackBar(context, 'Debes iniciar sesión', isError: true);
      return;
    }

    final address = auth.user?.address;
    final phone = auth.user?.phone;

    if (address == null || address.trim().isEmpty ||
        phone == null || phone.trim().isEmpty) {
      Helpers.showSnackBar(
        context,
        'Por favor, configura tu dirección y teléfono de envío antes de confirmar.',
        isError: true,
      );
      _showEditAddressDialog(context);
      return;
    }

    final order = await orders.placeOrder(
      userId: auth.user!.uid,
      items: cart.items,
      subtotal: cart.subtotal,
      tax: cart.tax,
      total: cart.total,
      paymentMethod: _selectedPaymentMethod?['name'] ?? 'Pago en efectivo',
      address: address,
      phone: phone,
    );

    if (!mounted) return;

    if (order != null) {
      setState(() => _orderPlaced = true);
      cart.clearCart();
    } else if (orders.errorMessage != null) {
      Helpers.showSnackBar(context, orders.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_orderPlaced) {
      return _buildSuccessView(theme);
    }

    final cart = context.watch<CartProvider>();

    // Redirigir al carrito general si el carrito está vacío y no se ha procesado una orden
    if (cart.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go(AppRoutes.cart);
        }
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final orders = context.watch<OrdersProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        title: const Text(AppStrings.orderSummary),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Order Items ──────────────────────────────────
                  Text(
                    'Productos (${cart.itemCount})',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ...cart.items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.backgroundLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.fastfood,
                                  color: AppColors.secondary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.productName,
                                      style: theme.textTheme.titleMedium),
                                  Text('x${item.quantity}',
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                            Text(
                              Formatters.currency(item.totalPrice),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      )),

                  const Divider(height: 32),

                  // ── Client Info ──────────────────────────────────
                  Text(
                    'Datos de Contacto',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 20, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              user?.displayName ?? 'Invitado',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.phone_outlined, size: 20, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              user?.phone != null && user!.phone!.isNotEmpty 
                                  ? user.phone! 
                                  : 'Teléfono no configurado',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: user?.phone != null && user!.phone!.isNotEmpty 
                                    ? null 
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Delivery Address ──────────────────────────────
                  Text(
                    AppStrings.deliveryAddress,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _showEditAddressDialog(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              user?.address != null && user!.address!.isNotEmpty
                                  ? user.address!
                                  : 'Presiona aquí para configurar tu dirección de entrega',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: user?.address != null && user!.address!.isNotEmpty
                                    ? null
                                    : AppColors.error,
                                fontWeight: user?.address != null && user!.address!.isNotEmpty
                                    ? null
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(Icons.edit_outlined,
                              size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Payment Method ───────────────────────────────
                  Text(
                    AppStrings.paymentMethod,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _showPaymentMethodSelector(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selectedPaymentMethod?['iconName'] == 'money'
                                ? Icons.attach_money
                                : _selectedPaymentMethod?['iconName'] == 'account_balance_wallet'
                                    ? Icons.account_balance_wallet
                                    : Icons.credit_card,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedPaymentMethod?['name'] ?? 'Cargando métodos...',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (_selectedPaymentMethod?['description'] != null)
                                  Text(
                                    _selectedPaymentMethod!['description'],
                                    style: theme.textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom Totals + Button ──────────────────────────────
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Row(label: AppStrings.subtotal,
                      value: Formatters.currency(cart.subtotal)),
                  const SizedBox(height: 6),
                  _Row(label: AppStrings.tax,
                      value: Formatters.currency(cart.tax)),
                  const Divider(height: 20),
                  _Row(
                    label: AppStrings.total,
                    value: Formatters.currency(cart.total),
                    isBold: true,
                  ),
                  const SizedBox(height: 20),
                  BkButton(
                    text: AppStrings.placeOrder,
                    icon: Icons.check_circle_outline,
                    isLoading: orders.isLoading,
                    onPressed: _placeOrder,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(ThemeData theme) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    color: AppColors.successLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 64,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  AppStrings.orderPlaced,
                  style: theme.textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.orderPlacedDesc,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.textTheme.bodySmall?.color,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                BkButton(
                  text: 'Ir al Inicio',
                  icon: Icons.home_outlined,
                  onPressed: () => context.go(AppRoutes.home),
                ),
                const SizedBox(height: 16),
                BkButton(
                  text: AppStrings.orderHistory,
                  icon: Icons.receipt_long_outlined,
                  isOutlined: true,
                  onPressed: () => context.go(AppRoutes.orders),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _Row({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            )
        : Theme.of(context).textTheme.bodyLarge;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
