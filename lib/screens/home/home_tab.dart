import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/weather_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/network_image_box.dart';
import '../../widgets/section_header.dart';
import '../apmc/apmc_screen.dart';
import '../articles/articles_home_screen.dart';
import '../shop/product_detail_screen.dart';
import '../shop/shop_screen.dart';
import '../social/social_feed_screen.dart';
import '../weather/weather_screen.dart';
import '../yojna/yojna_list_screen.dart';

/// Replaces DashboardFragment's grid of quick-access tiles + featured strip.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductsProvider>().load();
      _startLocationAndWeather();
    });
  }

  Future<void> _startLocationAndWeather() async {
    await _maybePromptForLocation();
    if (!mounted) return;
    // This is intentionally called after the Google profile prompt so the
    // browser/device location permission appears in a predictable order.
    await context.read<WeatherProvider>().load();
  }

  Future<void> _maybePromptForLocation() async {
    final auth = context.read<AuthProvider>();
    if (!auth.needsProfileCompletion) return;

    final stateCtrl = TextEditingController();
    final districtCtrl = TextEditingController();

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Tell us your farm location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This helps us show mandi prices and weather that are relevant to you.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            TextField(controller: stateCtrl, decoration: const InputDecoration(labelText: 'State')),
            const SizedBox(height: 10),
            TextField(controller: districtCtrl, decoration: const InputDecoration(labelText: 'District')),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () async {
              if (stateCtrl.text.trim().isEmpty || districtCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter both state and district.')),
                );
                return;
              }
              await context.read<AuthProvider>().completeProfile(
                    state: stateCtrl.text.trim(),
                    district: districtCtrl.text.trim(),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final products = context.watch<ProductsProvider>();
    final locationLabel = [auth.currentUser?.district, auth.currentUser?.state]
        .where((s) => s != null && s.isNotEmpty)
        .join(', ');

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Namaste, ${auth.currentUser?.name.split(' ').first ?? 'Farmer'}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              if (locationLabel.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.lightGreen.withOpacity(0.35), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, size: 14, color: AppColors.primaryGreenDark),
                      const SizedBox(width: 4),
                      Text(locationLabel, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.primaryGreenDark)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Here is what\'s happening on your farm today.', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 8,
            children: [
              _QuickTile(icon: Icons.wb_sunny_rounded, label: 'Weather', color: const Color(0xFF039BE5), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WeatherScreen()))),
              _QuickTile(icon: Icons.storefront_rounded, label: 'Shop', color: AppColors.primaryGreen, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()))),
              _QuickTile(icon: Icons.trending_up_rounded, label: 'Mandi', color: AppColors.accentBrown, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ApmcScreen()))),
              _QuickTile(icon: Icons.volunteer_activism_rounded, label: 'Yojna', color: const Color(0xFF8E24AA), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const YojnaListScreen()))),
              _QuickTile(icon: Icons.menu_book_rounded, label: 'Articles', color: const Color(0xFF6D4C41), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ArticlesHomeScreen()))),
              _QuickTile(icon: Icons.groups_rounded, label: 'Community', color: const Color(0xFFEF6C00), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SocialFeedScreen()))),
              _QuickTile(icon: Icons.eco_rounded, label: 'Seeds', color: const Color(0xFF43A047), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(initialCategory: 'seed')))),
              _QuickTile(icon: Icons.precision_manufacturing_rounded, label: 'Machines', color: const Color(0xFF5E35B1), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(initialCategory: 'machine')))),
            ],
          ),
          const SizedBox(height: 20),
          _LiveWeatherCard(),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Featured in Shop',
            onSeeAll: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
          ),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.featured.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final p = products.featured[i];
                return SizedBox(
                  width: 150,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: NetworkImageBox(
                              url: p.imageUrl.isNotEmpty ? p.imageUrl.first : '',
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                                const SizedBox(height: 2),
                                Text('₹${p.price}', style: const TextStyle(color: AppColors.primaryGreenDark, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveWeatherCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();
    if (weather.status == WeatherLoadStatus.loading || weather.status == WeatherLoadStatus.idle) {
      return Card(
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 12),
              Expanded(child: Text('Getting weather for your current location…')),
            ],
          ),
        ),
      );
    }
    if (weather.current == null || !weather.usingDeviceLocation) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.location_searching_rounded, color: AppColors.primaryGreen),
          title: const Text('Current-location weather'),
          subtitle: Text(weather.errorMessage ?? 'Allow location access to show weather only for your current location.'),
          trailing: IconButton(
            tooltip: 'Enable location',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<WeatherProvider>().load(),
          ),
        ),
      );
    }

    final current = weather.current!;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WeatherScreen())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(current.condition.materialIcon, size: 44, color: AppColors.primaryGreen),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Weather near ${weather.resolvedLocationLabel}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${current.main.temp.round()}°C • ${current.condition.description}', style: TextStyle(color: Colors.grey.shade700)),
                    const SizedBox(height: 3),
                    Text('Live from your device location', style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(color: color.withOpacity(0.14), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
