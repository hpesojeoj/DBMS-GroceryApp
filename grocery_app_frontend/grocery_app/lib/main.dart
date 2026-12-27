// lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'server_config.dart';
import 'splash_screen.dart'; // Import the new splash screen

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServerConfig.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, ProductProvider>(
          create: (_) => ProductProvider(),
          update: (ctx, auth, products) => products!
            ..authToken = auth.token
            ..onUnauthorized = auth.logout,
        ),
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(null, null, null),
          update: (ctx, auth, previousCart) =>
              CartProvider(auth.token, auth.userId, auth.logout),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (ctx, auth, _) => MaterialApp(
          // Start over with fresh screens on login/logout, so that a logout
          // also closes any screen opened on top of the home screen
          key: ValueKey(auth.isAuth),
          title: 'Grocery App',
          debugShowCheckedModeBanner: false, // Hides the debug banner
          theme: ThemeData(
            scaffoldBackgroundColor: const Color(
              0xFFF7F7F7,
            ), // Light grey background
            primaryColor: const Color(0xFF4CAF50), // A fresh green
            colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green)
                .copyWith(
                  secondary: const Color(0xFFFF9800),
                ), // A vibrant orange for accents
            textTheme: GoogleFonts.poppinsTextTheme(
              Theme.of(context).textTheme,
            ), // Modern font
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.black87),
              titleTextStyle: TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            ),
          ),
          home: auth.isAuth
              ? const HomeScreen()
              : FutureBuilder(
                  future: auth.tryAutoLogin(),
                  builder: (ctx, authResultSnapshot) {
                    if (authResultSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const SplashScreen(); // Show splash screen while checking auth
                    }
                    return const LoginScreen();
                  },
                ),
        ),
      ),
    );
  }
}
