import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/customer/home_screen.dart';
import 'screens/customer/order_history_screen.dart';
import 'screens/restaurant/add_bag_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/restaurant/restaurant_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReBite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD7582A),
          primary: const Color(0xFFD7582A), // Accent Color
          surface: Colors.white, // Primary BG
        ),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/role-selection': (context) => const RoleSelectionScreen(),
        '/customer-home': (context) => const CustomerHomeScreen(),
        '/order-history': (context) => const OrderHistoryScreen(),
        '/restaurant-dashboard': (context) => const RestaurantDashboardScreen(),
        '/add-bag': (context) => const AddBagScreen(),
      },
    );
  }
}
