import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

// Screens
import 'features/splash/splash_screen.dart';
import 'features/home/cart_screen.dart';
import 'features/home/favorites_screen.dart';
import 'features/orders_screen.dart';
import 'features/home/home_screen.dart';


// Providers
import 'core/theme/theme_provider.dart';

/// 🟣 Main entry point
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // ✅ Initialize Firebase

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const BuyFlyApp(),
    ),
  );
}

class BuyFlyApp extends StatelessWidget {
  const BuyFlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BuyFly Shop',

      /// 🌙 App Theme Setup
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF142861),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        textTheme: const TextTheme().apply(
          fontFamily: 'Poppins',
        ),
      ),

      /// 🧭 Routes Setup
      initialRoute: '/splash',
      routes: {
        '/home': (context) {
          final user = FirebaseAuth.instance.currentUser;
          final userName = user?.displayName ?? 'Guest';
          return HomeScreen(userName: userName);
        },
        '/cart': (context) => const CartScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/orders': (context) => const OrdersScreen(),
      },

      /// 🏁 App Entry Point

      home: const SplashScreen(),
    );
  }
}