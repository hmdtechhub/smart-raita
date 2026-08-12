import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../theme/app_theme.dart';
import '../apmc/apmc_screen.dart';
import '../articles/articles_home_screen.dart';
import '../auth/login_screen.dart';
import '../cart/cart_screen.dart';
import '../home/home_tab.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../shop/shop_screen.dart';
import '../social/social_feed_screen.dart';
import '../weather/weather_screen.dart';
import '../yojna/yojna_list_screen.dart';

/// Replaces DashboardActivity + DashboardFragment's bottom-nav shell, plus
/// the drawer menu, in a single adaptive layout: bottom nav on narrow
/// (phone) widths, a side rail on wide (tablet/web/desktop) widths — same
/// reactive state either way.
class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _tabIndex = 0;

  static const _tabs = [
    _TabItem('Home', Icons.home_outlined, Icons.home_rounded),
    _TabItem('Weather', Icons.wb_sunny_outlined, Icons.wb_sunny_rounded),
    _TabItem('Shop', Icons.storefront_outlined, Icons.storefront_rounded),
    _TabItem('Mandi', Icons.trending_up_outlined, Icons.trending_up_rounded),
    _TabItem('Community', Icons.groups_outlined, Icons.groups_rounded),
  ];

  static const _tabScreens = [
    HomeTab(),
    WeatherScreen(embedded: true),
    ShopScreen(embedded: true),
    ApmcScreen(embedded: true),
    SocialFeedScreen(embedded: true),
  ];

  void _openDrawerScreen(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to access your account.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log Out')),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!mounted) return;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final cartCount = context.watch<CartProvider>().itemCount;
    final isWide = MediaQuery.of(context).size.width >= 800;

    final body = IndexedStack(index: _tabIndex, children: _tabScreens);

    final drawer = _AppDrawer(
      userName: user?.name ?? 'Farmer',
      userEmail: user?.email ?? '',
      onYojna: () => _openDrawerScreen(const YojnaListScreen()),
      onArticles: () => _openDrawerScreen(const ArticlesHomeScreen()),
      onOrders: () => _openDrawerScreen(const OrdersScreen()),
      onProfile: () => _openDrawerScreen(const ProfileScreen()),
      onLogout: _logout,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_tabIndex].label == 'Home' ? 'Agri India' : _tabs[_tabIndex].label),
        actions: [
          IconButton(
            tooltip: 'Cart',
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: isWide ? null : drawer,
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _tabIndex,
                  onDestinationSelected: (i) => setState(() => _tabIndex = i),
                  labelType: NavigationRailLabelType.all,
                  leading: const SizedBox(height: 8),
                  destinations: _tabs
                      .map((t) => NavigationRailDestination(
                            icon: Icon(t.icon),
                            selectedIcon: Icon(t.activeIcon),
                            label: Text(t.label),
                          ))
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                SizedBox(width: 220, child: drawer),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: isWide
          ? null
          : BottomNavigationBar(
              currentIndex: _tabIndex,
              onTap: (i) => setState(() => _tabIndex = i),
              items: _tabs
                  .map((t) => BottomNavigationBarItem(
                        icon: Icon(t.icon),
                        activeIcon: Icon(t.activeIcon),
                        label: t.label,
                      ))
                  .toList(),
            ),
    );
  }
}

class _TabItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _TabItem(this.label, this.icon, this.activeIcon);
}

class _AppDrawer extends StatelessWidget {
  final String userName;
  final String userEmail;
  final VoidCallback onYojna;
  final VoidCallback onArticles;
  final VoidCallback onOrders;
  final VoidCallback onProfile;
  final VoidCallback onLogout;

  const _AppDrawer({
    required this.userName,
    required this.userEmail,
    required this.onYojna,
    required this.onArticles,
    required this.onOrders,
    required this.onProfile,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              color: AppColors.primaryGreen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: AppColors.primaryGreenDark, size: 28),
                  ),
                  const SizedBox(height: 12),
                  Text(userName, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                  Text(userEmail, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.volunteer_activism_outlined),
              title: const Text('Krishi Yojna'),
              subtitle: const Text('Government schemes'),
              onTap: onYojna,
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Articles'),
              subtitle: const Text('Fruits & Machines guides'),
              onTap: onArticles,
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('My Orders'),
              onTap: onOrders,
            ),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: const Text('Profile'),
              onTap: onProfile,
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Log Out', style: TextStyle(color: AppColors.danger)),
              onTap: onLogout,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
