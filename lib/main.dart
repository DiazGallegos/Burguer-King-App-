import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:burgerking/core/constants/app_theme.dart';
import 'package:burgerking/core/constants/app_strings.dart';
import 'package:burgerking/core/services/navigation_service.dart';
import 'package:go_router/go_router.dart';
import 'package:burgerking/features/auth/providers/auth_provider.dart';
import 'package:burgerking/features/menu/providers/menu_provider.dart';
import 'package:burgerking/features/cart/providers/cart_provider.dart';
import 'package:burgerking/features/orders/providers/orders_provider.dart';
import 'package:burgerking/features/profile/providers/profile_provider.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:burgerking/shared/models/user_model.dart';
import 'package:burgerking/features/menu/services/menu_service.dart';
import 'package:burgerking/firebase_options.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await initializeDateFormatting('es');
  } catch (e) {
    debugPrint('Error al inicializar formato de fechas: $e');
  }

  // Try to initialize Firebase; if not configured yet, continue without it
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await _autoSeedFirebase();
  } catch (e) {
    debugPrint('Firebase not configured yet: $e');
  }

  final profileProvider = ProfileProvider();
  await profileProvider.init();

  runApp(BurgerKingApp(profileProvider: profileProvider));
}

Future<void> _autoSeedFirebase() async {
  if (Firebase.apps.isEmpty) return;

  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  // 1. Seed Products if Firestore products collection is empty
  try {
    final productsCollection = firestore.collection('products');
    final snapshot = await productsCollection.limit(1).get();
    if (snapshot.docs.isEmpty) {
      debugPrint('Firestore products collection is empty. Seeding initial BK products...');
      final menuService = MenuService();
      await menuService.seedProducts();
      debugPrint('Initial products seeded successfully.');
    } else {
      debugPrint('Firestore products collection already has data. Skipping products seed.');
    }
  } catch (e) {
    debugPrint('Error auto-seeding products: $e');
  }

  // 2. Seed Admin User if not already registered
  try {
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: 'admin123@gmail.com',
        password: 'admin123',
      );
      final user = credential.user!;
      await user.updateDisplayName('BK Admin');

      final adminModel = UserModel(
        uid: user.uid,
        email: 'admin123@gmail.com',
        displayName: 'BK Admin',
        role: 'admin',
        createdAt: DateTime.now(),
      );

      await firestore
          .collection('users')
          .doc(user.uid)
          .set(adminModel.toFirestore());

      debugPrint('Admin user registered and profile created in Firestore successfully.');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        debugPrint('Admin user already exists in Firebase Auth.');
        
        // Ensure admin profile exists in Firestore users collection
        try {
          final query = await firestore
              .collection('users')
              .where('email', isEqualTo: 'admin123@gmail.com')
              .limit(1)
              .get();

          if (query.docs.isEmpty) {
            debugPrint('Admin profile missing in Firestore. Creating one...');
            final loginCred = await auth.signInWithEmailAndPassword(
              email: 'admin123@gmail.com',
              password: 'admin123',
            );
            final user = loginCred.user!;
            final adminModel = UserModel(
              uid: user.uid,
              email: 'admin123@gmail.com',
              displayName: 'BK Admin',
              role: 'admin',
              createdAt: DateTime.now(),
            );
            await firestore
                .collection('users')
                .doc(user.uid)
                .set(adminModel.toFirestore());
            await auth.signOut();
            debugPrint('Admin profile recreated successfully.');
          }
        } catch (ex) {
          debugPrint('Error checking/recreating Firestore profile: $ex');
        }
      } else {
        debugPrint('Error registering admin user: ${e.message}');
      }
    }
  } catch (e) {
    debugPrint('Error in admin auto-seeding workflow: $e');
  }

  // 3. Seed Payment Methods if Firestore payment_methods collection is empty
  try {
    final paymentMethodsCol = firestore.collection('payment_methods');
    final snapshot = await paymentMethodsCol.limit(1).get();
    if (snapshot.docs.isEmpty) {
      debugPrint('Firestore payment_methods collection is empty. Seeding initial BK payment methods...');
      final methods = [
        {
          'name': 'Pago en efectivo',
          'iconName': 'money',
          'description': 'Paga al recibir tu pedido',
          'isActive': true,
        },
        {
          'name': 'Tarjeta de Crédito',
          'iconName': 'credit_card',
          'description': 'Visa, Mastercard, American Express',
          'isActive': true,
        },
        {
          'name': 'Tarjeta de Débito',
          'iconName': 'credit_card',
          'description': 'Tarjeta de nómina o de ahorros',
          'isActive': true,
        },
        {
          'name': 'Mercado Pago',
          'iconName': 'account_balance_wallet',
          'description': 'Paga con tu cuenta o tarjeta Mercado Pago',
          'isActive': true,
        },
      ];
      for (final m in methods) {
        await paymentMethodsCol.add(m);
      }
      debugPrint('Initial payment methods seeded successfully.');
    } else {
      debugPrint('Firestore payment_methods collection already has data. Skipping seed.');
    }
  } catch (e) {
    debugPrint('Error auto-seeding payment methods: $e');
  }
}

class BurgerKingApp extends StatefulWidget {
  final ProfileProvider profileProvider;

  const BurgerKingApp({super.key, required this.profileProvider});

  @override
  State<BurgerKingApp> createState() => _BurgerKingAppState();
}

class _BurgerKingAppState extends State<BurgerKingApp> {
  late final AuthProvider _authProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _authProvider.init();
    _router = NavigationService.router(_authProvider);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider.value(value: widget.profileProvider),
        ChangeNotifierProvider(create: (_) => CartBadgeNotifier()),
      ],
      child: Consumer2<AuthProvider, ProfileProvider>(
        builder: (context, auth, profile, _) {
          // Sync cart badge count
          final cartProvider = context.watch<CartProvider>();
          final badge = context.read<CartBadgeNotifier>();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            badge.update(cartProvider.itemCount);
          });

          return MaterialApp.router(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: profile.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
