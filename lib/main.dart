import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:orvana/core/routes/app_routes.dart';
import 'package:orvana/core/theme/app_theme.dart';
import 'package:orvana/firebase_options.dart';
import 'package:orvana/providers/auth_provider.dart';
import 'package:orvana/providers/cart_provider.dart';
import 'package:orvana/providers/favorites_provider.dart';
import 'package:orvana/providers/notification_provider.dart';
import 'package:orvana/providers/order_provider.dart';
import 'package:orvana/providers/product_provider.dart';
import 'package:orvana/providers/theme_provider.dart';
import 'package:orvana/screens/admin_dashboard_screen.dart';
import 'package:orvana/screens/favorites_screen.dart';
import 'package:orvana/screens/login_screen.dart';
import 'package:orvana/screens/main_shell_screen.dart';
import 'package:orvana/screens/notifications_screen.dart';
import 'package:orvana/screens/orders_screen.dart';
import 'package:orvana/screens/register_screen.dart';
import 'package:orvana/screens/splash_screen.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const OrvanaApp(),
    ),
  );
}

class OrvanaApp extends StatelessWidget {
  const OrvanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return MaterialApp(
      title: 'Orvana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.register: (_) => const RegisterScreen(),
        AppRoutes.mainShell: (_) => const MainShellScreen(),
        AppRoutes.favorites: (_) => const FavoritesScreen(),
        AppRoutes.orders: (_) => const OrdersScreen(),
        AppRoutes.notifications: (_) => const NotificationsScreen(),
        AppRoutes.adminDashboard: (_) => const AdminDashboardScreen(),
      },
    );
  }
}