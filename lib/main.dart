
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'config/app_colors.dart';

// Auth Screens
import 'screens/auth/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

// Customer Screens
import 'screens/customer/home_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/checkout_screen.dart';
import 'screens/customer/my_orders_screen.dart';
import 'screens/customer/profile_screen.dart';
import 'screens/customer/edit_profile_screen.dart';
import 'screens/customer/change_password_screen.dart';
import 'screens/customer/product_screen.dart';
import 'screens/customer/detail_order_screen.dart';

// Admin Screens
import 'screens/admin/dashboard_screen.dart';
import 'screens/admin/detail_order_screen.dart' as admin;

void main() {
  runApp(const FloraCraftApp());
}

class FloraCraftApp extends StatelessWidget {
  const FloraCraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FloraCraft',

      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.background,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
      ),

      initialRoute: '/welcome',

      routes: {
        // Auth
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // Customer
        '/home': (context) => const HomeScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/my-orders': (context) => const MyOrdersScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/edit-profile': (context) => const EditProfileScreen(),
        '/change-password': (context) =>
            const ChangePasswordScreen(),
        '/products': (context) => const ProductScreen(),

        '/order-detail': (context) {
          final orderId =
              ModalRoute.of(context)!.settings.arguments as int;

          return DetailOrderScreen(orderId: orderId);
        },

        // Admin
        '/admin-dashboard': (context) => const DashboardScreen(),

        '/admin-order-detail': (context) {
          final orderId =
              ModalRoute.of(context)!.settings.arguments as int;

          return admin.AdminDetailOrderScreen(
            orderId: orderId,
          );
        },
      },
    );
  }
}
