import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_colors.dart';
import 'package:burgerking/core/constants/app_strings.dart';
import 'package:burgerking/core/constants/app_validators.dart';
import 'package:burgerking/core/utils/helpers.dart';
import 'package:burgerking/features/auth/providers/auth_provider.dart';
import 'package:burgerking/shared/widgets/bk_button.dart';
import 'package:burgerking/shared/widgets/bk_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      displayName: _nameCtrl.text,
    );

    if (!mounted) return;
    if (!success && auth.errorMessage != null) {
      Helpers.showSnackBar(context, auth.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // ── Header ──────────────────────────────────────
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_add_alt_1,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.register,
                    style: theme.textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.createAccountDesc,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Name ────────────────────────────────────────
                  BkTextField(
                    label: AppStrings.fullName,
                    controller: _nameCtrl,
                    prefixIcon: Icons.person_outline,
                    validator: AppValidators.name,
                  ),
                  const SizedBox(height: 16),

                  // ── Email ───────────────────────────────────────
                  BkTextField(
                    label: AppStrings.email,
                    controller: _emailCtrl,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: AppValidators.email,
                  ),
                  const SizedBox(height: 16),

                  // ── Password ────────────────────────────────────
                  BkTextField(
                    label: AppStrings.password,
                    controller: _passwordCtrl,
                    prefixIcon: Icons.lock_outline,
                    obscureText: true,
                    validator: AppValidators.password,
                  ),
                  const SizedBox(height: 16),

                  // ── Confirm Password ────────────────────────────
                  BkTextField(
                    label: AppStrings.confirmPassword,
                    controller: _confirmCtrl,
                    prefixIcon: Icons.lock_outline,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) =>
                        AppValidators.confirmPassword(v, _passwordCtrl.text),
                  ),
                  const SizedBox(height: 32),

                  // ── Register Button ─────────────────────────────
                  BkButton(
                    text: AppStrings.register,
                    isLoading: auth.isLoading,
                    onPressed: _register,
                  ),
                  const SizedBox(height: 24),

                  // ── Login Link ──────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.haveAccount,
                        style: theme.textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: const Text(AppStrings.login),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }
}
