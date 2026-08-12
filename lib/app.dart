import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/apmc_provider.dart';
import 'providers/articles_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/products_provider.dart';
import 'providers/social_provider.dart';
import 'providers/weather_provider.dart';
import 'providers/yojna_provider.dart';
import 'screens/dashboard/dashboard_shell.dart';
import 'screens/intro/intro_screen.dart';
import 'theme/app_theme.dart';

class SmartRaitaApp extends StatelessWidget {
  const SmartRaitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..restoreSession()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductsProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => ApmcProvider()),
        ChangeNotifierProvider(create: (_) => ArticlesProvider()),
        ChangeNotifierProvider(create: (_) => YojnaProvider()),
        ChangeNotifierProvider(create: (_) => SocialProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
      ],
      child: MaterialApp(
        title: 'Smart Raita',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _RootGate(),
      ),
    );
  }
}

/// Waits for the auth session to be restored from local storage, then
/// routes to the dashboard (signed in) or the onboarding/login flow
/// (signed out) — replaces SplashActivity's role in the original app.
class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  @override
  void initState() {
    super.initState();
    // Kick the cart off restoring alongside auth so it's ready once the
    // dashboard renders.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().restore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.unknown:
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.eco_rounded, size: 56, color: AppColors.primaryGreen),
                SizedBox(height: 16),
                CircularProgressIndicator(),
              ],
            ),
          ),
        );
      case AuthStatus.signedIn:
        return const DashboardShell();
      case AuthStatus.signedOut:
        return const IntroScreen();
    }
  }
}
