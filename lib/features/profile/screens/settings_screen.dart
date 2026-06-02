import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_colors.dart';
import 'package:burgerking/core/constants/app_strings.dart';
import 'package:burgerking/core/constants/app_routes.dart';
import 'package:burgerking/features/auth/providers/auth_provider.dart';
import 'package:burgerking/features/profile/providers/profile_provider.dart';
import 'package:burgerking/features/orders/providers/orders_provider.dart';
import 'package:burgerking/features/cart/providers/cart_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = context.watch<ProfileProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // ── Appearance ────────────────────────────────────────
          Text(
            'Apariencia',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Container(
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
            child: SwitchListTile(
              title: Text(AppStrings.darkMode, style: theme.textTheme.titleMedium),
              subtitle: Text(
                profile.isDarkMode ? 'Activado' : 'Desactivado',
                style: theme.textTheme.bodySmall,
              ),
              secondary: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  profile.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  color: AppColors.primary,
                ),
              ),
              value: profile.isDarkMode,
              onChanged: (_) => profile.toggleDarkMode(),
              activeThumbColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
            ),
          ),
          const SizedBox(height: 32),

          // ── Account ──────────────────────────────────────────
          Text(
            'Cuenta',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Container(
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
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.person_outline,
                  title: AppStrings.editProfile,
                  onTap: () => _showEditProfileDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ── About ────────────────────────────────────────────
          Text(
            AppStrings.about,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Container(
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
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.info_outline,
                  title: 'Acerca de la App',
                  trailing: Text(
                    AppStrings.version,
                    style: theme.textTheme.bodySmall,
                  ),
                  onTap: () => _showAboutDialog(context),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.description_outlined,
                  title: 'Términos y Condiciones',
                  onTap: () => _showTermsDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ── Logout ───────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                await auth.logout();
                if (context.mounted) {
                  context.read<ProfileProvider>().clearState();
                  context.read<OrdersProvider>().clearState();
                  context.read<CartProvider>().clearCart();
                  context.go(AppRoutes.login);
                }
              },
              icon: const Icon(Icons.logout, color: AppColors.error),
              label: Text(
                AppStrings.logout,
                style: TextStyle(color: AppColors.error),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AboutDialog(
        applicationName: AppStrings.appName,
        applicationVersion: '1.0.0',
        applicationIcon: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.lunch_dining, color: Colors.white, size: 28),
        ),
        children: [
          const Text(
            'Aplicación demo construida con Flutter y Firebase.\n'
            '${AppStrings.appTagline}',
          ),
        ],
      ),
    );
  }
  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: const Text('Términos y Condiciones'),
          content: SizedBox(
            width: double.maxFinite,
            child: Scrollbar(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Bienvenido a Burger King App. Al descargar o usar la aplicación, usted acepta estos términos de servicio de manera incondicional.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '1. Uso de la Aplicación',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Esta aplicación es para uso personal y no comercial. Usted se compromete a no utilizar la aplicación para fines ilegales o no autorizados.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '2. Cuentas de Usuario',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Usted es responsable de mantener la confidencialidad de sus credenciales de inicio de sesión y de todas las actividades que ocurran bajo su cuenta.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '3. Pedidos y Precios',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Todos los pedidos realizados a través de la aplicación están sujetos a la disponibilidad del producto y a la confirmación de la tienda correspondiente. Nos reservamos el derecho de modificar los precios en cualquier momento sin previo aviso.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '4. Limitación de Responsabilidad',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'La aplicación se proporciona "tal cual" y sin garantías. Burger King App no será responsable por daños indirectos, incidentales o consecuentes derivados del uso de la aplicación.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '5. Modificaciones',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Nos reservamos el derecho de modificar estos Términos y Condiciones en cualquier momento. El uso continuado de la aplicación constituye la aceptación de dichos cambios.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final nameCtrl = TextEditingController(text: user.displayName);
    final phoneCtrl = TextEditingController(text: user.phone ?? '');
    final addressCtrl = TextEditingController(text: user.address ?? '');
    final photoUrlCtrl = TextEditingController(text: user.photoUrl ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Editar Perfil'),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Live Photo Preview
                        Center(
                          child: Stack(
                            children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.2),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: photoUrlCtrl.text.isNotEmpty
                                      ? Image.network(
                                          photoUrlCtrl.text.trim(),
                                          width: 90,
                                          height: 90,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Center(
                                            child: Text(
                                              nameCtrl.text.isNotEmpty
                                                  ? nameCtrl.text[0].toUpperCase()
                                                  : '?',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 32,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Center(
                                          child: Text(
                                            nameCtrl.text.isNotEmpty
                                                ? nameCtrl.text[0].toUpperCase()
                                                : '?',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 32,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Email (Read Only)
                        TextFormField(
                          initialValue: user.email,
                          decoration: const InputDecoration(
                            labelText: 'Correo Electrónico (No editable)',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          readOnly: true,
                          enabled: false,
                        ),
                        const SizedBox(height: 16),
                        
                        // Name
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nombre',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Ingresa tu nombre' : null,
                          onChanged: (val) {
                            setDialogState(() {});
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Photo URL
                        TextFormField(
                          controller: photoUrlCtrl,
                          decoration: const InputDecoration(
                            labelText: 'URL de la Foto de Perfil',
                            prefixIcon: Icon(Icons.image_outlined),
                            hintText: 'https://...',
                          ),
                          onChanged: (val) {
                            setDialogState(() {});
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Phone
                        TextFormField(
                          controller: phoneCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Teléfono',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        
                        // Address
                        TextFormField(
                          controller: addressCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Dirección',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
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
                        displayName: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        address: addressCtrl.text.trim(),
                        photoUrl: photoUrlCtrl.text.trim(),
                      );

                      if (success) {
                        final updatedUser = user.copyWith(
                          displayName: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          address: addressCtrl.text.trim(),
                          photoUrl: photoUrlCtrl.text.trim(),
                        );
                        authProvider.updateLocalUser(updatedUser);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Perfil actualizado correctamente')),
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(profileProvider.errorMessage ?? 'Error al actualizar perfil')),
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
      },
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: theme.textTheme.titleMedium),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
