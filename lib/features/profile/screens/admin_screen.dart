import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_colors.dart';
import 'package:burgerking/features/menu/providers/menu_provider.dart';
import 'package:burgerking/features/orders/providers/orders_provider.dart';
import 'package:burgerking/features/profile/providers/profile_provider.dart';
import 'package:burgerking/shared/models/product_model.dart';
import 'package:burgerking/shared/models/order_model.dart';
import 'package:burgerking/shared/models/user_model.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final TextEditingController _prodSearchCtrl = TextEditingController();
  final TextEditingController _userSearchCtrl = TextEditingController();
  final TextEditingController _catSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().loadProducts();
      context.read<OrdersProvider>().loadAllOrdersAdmin();
      context.read<ProfileProvider>().loadAllUsersAdmin();
    });
  }

  @override
  void dispose() {
    _prodSearchCtrl.dispose();
    _userSearchCtrl.dispose();
    _catSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panel de Administración'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(icon: Icon(Icons.lunch_dining), text: 'Productos'),
              Tab(icon: Icon(Icons.folder), text: 'Categorías'),
              Tab(icon: Icon(Icons.receipt_long), text: 'Pedidos'),
              Tab(icon: Icon(Icons.people), text: 'Usuarios'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<MenuProvider>().loadProducts();
                context.read<OrdersProvider>().loadAllOrdersAdmin();
                context.read<ProfileProvider>().loadAllUsersAdmin();
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _buildProductsTab(),
            _buildCategoriesTab(),
            _buildOrdersTab(),
            _buildUsersTab(),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // ── TAB 1: PRODUCTOS (CRUD) ──────────────────────────────────────────────
  // =========================================================================
  Widget _buildProductsTab() {
    final theme = Theme.of(context);
    final menuProvider = context.watch<MenuProvider>();
    final products = menuProvider.products;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _prodSearchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Buscar productos...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (v) => menuProvider.search(v),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _showProductDialog(context),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Nuevo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: menuProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : products.isEmpty
                  ? const Center(child: Text('No hay productos.'))
                  : ListView.builder(
                      itemCount: products.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, idx) {
                        final product = products[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: AppColors.divider),
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                product.imageUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 50,
                                  height: 50,
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  child: const Icon(Icons.fastfood, color: AppColors.primary),
                                ),
                              ),
                            ),
                            title: Text(product.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            subtitle: Text('\$${product.price.toStringAsFixed(2)} • ${product.calories} kcal', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                  onPressed: () => _showProductDialog(context, product: product),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _confirmDeleteProduct(context, product),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  void _showProductDialog(BuildContext context, {ProductModel? product}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: product?.name ?? '');
    final descCtrl = TextEditingController(text: product?.description ?? '');
    final priceCtrl = TextEditingController(text: product?.price.toString() ?? '');
    final calCtrl = TextEditingController(text: product?.calories.toString() ?? '');
    final imgCtrl = TextEditingController(text: product?.imageUrl ?? '');
    String selectedCat = product?.category ?? 'burgers';
    bool isFeatured = product?.isFeatured ?? false;
    bool isActive = product?.isActive ?? true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(product == null ? 'Agregar Producto' : 'Editar Producto'),
              content: SizedBox(
                width: 450,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Nombre del Producto'),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descCtrl,
                          decoration: const InputDecoration(labelText: 'Descripción'),
                          maxLines: 2,
                          validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: priceCtrl,
                                decoration: const InputDecoration(labelText: 'Precio (\$)'),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Requerido';
                                  if (double.tryParse(v) == null) return 'Inválido';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: calCtrl,
                                decoration: const InputDecoration(labelText: 'Calorías (kcal)'),
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Requerido';
                                  if (int.tryParse(v) == null) return 'Inválido';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedCat,
                          decoration: const InputDecoration(labelText: 'Categoría'),
                          items: MenuProvider.categories
                              .where((c) => c['id'] != 'all')
                              .map((c) => DropdownMenuItem(value: c['id'].toString(), child: Text(c['name'].toString())))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() {
                                selectedCat = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: imgCtrl,
                          decoration: const InputDecoration(labelText: 'URL de la Imagen'),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          title: const Text('Destacado'),
                          value: isFeatured,
                          onChanged: (val) => setDialogState(() => isFeatured = val),
                          contentPadding: EdgeInsets.zero,
                        ),
                        SwitchListTile(
                          title: const Text('Activo'),
                          value: isActive,
                          onChanged: (val) => setDialogState(() => isActive = val),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState?.validate() ?? false) {
                      final menuProvider = context.read<MenuProvider>();
                      final item = ProductModel(
                        id: product?.id ?? '',
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        price: double.parse(priceCtrl.text),
                        calories: int.parse(calCtrl.text),
                        category: selectedCat,
                        imageUrl: imgCtrl.text.trim(),
                        isFeatured: isFeatured,
                        isActive: isActive,
                      );

                      bool success = product == null
                          ? await menuProvider.addProduct(item)
                          : await menuProvider.updateProduct(item);

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(success ? 'Producto guardado' : 'Error al guardar')),
                        );
                      }
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteProduct(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar Producto'),
          content: Text('¿Desea eliminar "${product.name}"?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final success = await context.read<MenuProvider>().deleteProduct(product.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(success ? 'Eliminado' : 'Error')),
                  );
                }
              },
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // =========================================================================
  // ── TAB 2: CATEGORÍAS (CRUD) ─────────────────────────────────────────────
  // =========================================================================
  Widget _buildCategoriesTab() {
    final theme = Theme.of(context);
    // Exclude the 'Todos' category for management
    final categoriesList = MenuProvider.categories.where((c) => c['id'] != 'all').toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Gestión de Categorías del Catálogo',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showCategoryDialog(context),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Nueva'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: categoriesList.isEmpty
              ? const Center(child: Text('No hay categorías.'))
              : ListView.builder(
                  itemCount: categoriesList.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, idx) {
                    final cat = categoriesList[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppColors.divider),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(cat['icon'] as IconData?, color: AppColors.primary),
                        ),
                        title: Text(
                          cat['name'].toString(),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('ID: ${cat['id']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                              onPressed: () => _showCategoryDialog(context, category: cat),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _confirmDeleteCategory(context, cat['id'].toString()),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showCategoryDialog(BuildContext context, {Map<String, dynamic>? category}) {
    final formKey = GlobalKey<FormState>();
    final idCtrl = TextEditingController(text: category?.containsKey('id') == true ? category!['id'] : '');
    final nameCtrl = TextEditingController(text: category?.containsKey('name') == true ? category!['name'] : '');
    
    // Default Icon codes
    final List<Map<String, dynamic>> iconsList = [
      {'name': 'Comida', 'icon': Icons.lunch_dining, 'code': Icons.lunch_dining.codePoint},
      {'name': 'Rápida', 'icon': Icons.fastfood, 'code': Icons.fastfood.codePoint},
      {'name': 'Bebida', 'icon': Icons.local_drink, 'code': Icons.local_drink.codePoint},
      {'name': 'Postre', 'icon': Icons.icecream, 'code': Icons.icecream.codePoint},
      {'name': 'Menú', 'icon': Icons.set_meal, 'code': Icons.set_meal.codePoint},
      {'name': 'Restaurante', 'icon': Icons.restaurant_menu, 'code': Icons.restaurant_menu.codePoint},
      {'name': 'Tarta', 'icon': Icons.cake, 'code': Icons.cake.codePoint},
      {'name': 'Galleta', 'icon': Icons.cookie, 'code': Icons.cookie.codePoint},
    ];

    int selectedIconCode = category != null && category['icon'] != null
        ? (category['icon'] as IconData).codePoint
        : Icons.lunch_dining.codePoint;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(category == null ? 'Agregar Categoría' : 'Editar Categoría'),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: idCtrl,
                          decoration: const InputDecoration(labelText: 'ID de la Categoría (Ej: burgers, drinks)'),
                          enabled: category == null, // ID is immutable once set
                          validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Nombre de la Categoría'),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                        ),
                        const SizedBox(height: 16),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Seleccionar Icono:', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: iconsList.map((iconMap) {
                            final code = iconMap['code'] as int;
                            final isSelected = selectedIconCode == code;
                            return InkWell(
                              onTap: () {
                                setDialogState(() {
                                  selectedIconCode = code;
                                });
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withValues(alpha: 0.2)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(iconMap['icon'] as IconData?, color: isSelected ? AppColors.primary : Colors.grey),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState?.validate() ?? false) {
                      final menuProvider = context.read<MenuProvider>();
                      bool success;
                      if (category == null) {
                        success = await menuProvider.addCategory(idCtrl.text.trim(), nameCtrl.text.trim(), selectedIconCode);
                      } else {
                        success = await menuProvider.updateCategory(idCtrl.text.trim(), nameCtrl.text.trim(), selectedIconCode);
                      }

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(success ? 'Categoría guardada' : 'Error al guardar')),
                        );
                      }
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCategory(BuildContext context, String catId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar Categoría'),
          content: Text('¿Está seguro de que desea eliminar la categoría "$catId"?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final success = await context.read<MenuProvider>().deleteCategory(catId);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(success ? 'Eliminada' : 'Error')),
                  );
                }
              },
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // =========================================================================
  // ── TAB 3: PEDIDOS (CRUD) ────────────────────────────────────────────────
  // =========================================================================
  Widget _buildOrdersTab() {
    final theme = Theme.of(context);
    final ordersProvider = context.watch<OrdersProvider>();
    final orders = ordersProvider.allAdminOrders;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Pedidos de todos los usuarios',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
        Expanded(
          child: ordersProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : orders.isEmpty
                  ? const Center(child: Text('No hay pedidos en el sistema.'))
                  : ListView.builder(
                      itemCount: orders.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, idx) {
                        final order = orders[idx];
                        Color statusColor;
                        String statusName;
                        switch (order.status) {
                          case 'pending':
                            statusColor = Colors.orange;
                            statusName = 'Pendiente';
                          case 'preparing':
                            statusColor = Colors.blue;
                            statusName = 'Preparando';
                          case 'completed':
                            statusColor = Colors.green;
                            statusName = 'Entregado';
                          case 'cancelled':
                            statusColor = Colors.red;
                            statusName = 'Cancelado';
                          default:
                            statusColor = Colors.grey;
                            statusName = order.status;
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: AppColors.divider),
                          ),
                          child: ListTile(
                            title: Text('Pedido #${order.id.isNotEmpty ? order.id.substring(0, 8) : "local"}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text('${order.items.length} productos • \$${order.total.toStringAsFixed(2)}', style: theme.textTheme.bodyMedium),
                                const SizedBox(height: 4),
                                Text('Envío: ${order.address}', style: theme.textTheme.bodySmall),
                                Text('Tel: ${order.phone}', style: theme.textTheme.bodySmall),
                                Text('Pago: ${order.paymentMethod}', style: theme.textTheme.bodySmall),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                  child: Text(statusName, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_road, color: Colors.blue),
                                  onPressed: () => _showOrderStatusDialog(context, order),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _confirmDeleteOrder(context, order.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  void _showOrderStatusDialog(BuildContext context, OrderModel order) {
    String currentStatus = order.status;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Gestionar Pedido'),
          content: DropdownButtonFormField<String>(
            initialValue: currentStatus,
            decoration: const InputDecoration(labelText: 'Cambiar Estado del Pedido'),
            items: const [
              DropdownMenuItem(value: 'pending', child: Text('Pendiente')),
              DropdownMenuItem(value: 'preparing', child: Text('Preparando')),
              DropdownMenuItem(value: 'completed', child: Text('Entregado')),
              DropdownMenuItem(value: 'cancelled', child: Text('Cancelado')),
            ],
            onChanged: (val) {
              if (val != null) {
                currentStatus = val;
              }
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final success = await context.read<OrdersProvider>().updateOrderStatusAdmin(order.id, currentStatus);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(success ? 'Estado actualizado' : 'Error')),
                  );
                }
              },
              child: const Text('Actualizar'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteOrder(BuildContext context, String orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar Pedido'),
          content: const Text('¿Desea eliminar este pedido del sistema permanentemente?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final success = await context.read<OrdersProvider>().deleteOrderAdmin(orderId);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(success ? 'Eliminado' : 'Error')),
                  );
                }
              },
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // =========================================================================
  // ── TAB 4: USUARIOS (CRUD) ───────────────────────────────────────────────
  // =========================================================================
  Widget _buildUsersTab() {
    final theme = Theme.of(context);
    final profileProvider = context.watch<ProfileProvider>();
    final users = profileProvider.allUsers;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Gestión de Roles y Usuarios registrados',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
        Expanded(
          child: profileProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : users.isEmpty
                  ? const Center(child: Text('No hay usuarios.'))
                  : ListView.builder(
                      itemCount: users.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, idx) {
                        final u = users[idx];
                        final isAdmin = u.isAdmin;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: AppColors.divider),
                          ),
                          child: ListTile(
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: u.photoUrl != null && u.photoUrl!.isNotEmpty
                                    ? Image.network(u.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => Center(child: Text(u.displayName.isNotEmpty ? u.displayName[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))
                                    : Center(child: Text(u.displayName.isNotEmpty ? u.displayName[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              ),
                            ),
                            title: Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.email, style: theme.textTheme.bodySmall),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isAdmin ? Colors.red.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(isAdmin ? 'Administrador' : 'Usuario', style: TextStyle(color: isAdmin ? Colors.red : Colors.blue, fontWeight: FontWeight.bold, fontSize: 10)),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.manage_accounts, color: Colors.blue),
                                  onPressed: () => _showUserRoleDialog(context, u),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _confirmDeleteUser(context, u),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  void _showUserRoleDialog(BuildContext context, UserModel u) {
    String currentRole = u.role;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Gestionar Rol de Usuario'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Usuario: ${u.displayName}'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: currentRole,
                decoration: const InputDecoration(labelText: 'Rol del Usuario'),
                items: const [
                  DropdownMenuItem(value: 'user', child: Text('Usuario Regular')),
                  DropdownMenuItem(value: 'admin', child: Text('Administrador')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    currentRole = val;
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final success = await context.read<ProfileProvider>().updateUserRoleAdmin(u.uid, currentRole);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(success ? 'Rol actualizado' : 'Error')),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteUser(BuildContext context, UserModel u) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar Usuario'),
          content: Text('¿Desea eliminar al usuario "${u.displayName}" permanentemente?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final success = await context.read<ProfileProvider>().deleteUserAdmin(u.uid);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(success ? 'Eliminado' : 'Error')),
                  );
                }
              },
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
