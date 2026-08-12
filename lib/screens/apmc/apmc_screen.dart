import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/apmc_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/network_image_box.dart';

/// Replaces APMCFragment. District-searchable mandi price board, defaulting
/// to a rich Karnataka dataset with suggestions as you type.
class ApmcScreen extends StatefulWidget {
  final bool embedded;
  const ApmcScreen({super.key, this.embedded = false});

  @override
  State<ApmcScreen> createState() => _ApmcScreenState();
}

class _ApmcScreenState extends State<ApmcScreen> {
  final _districtCtrl = TextEditingController();
  final _commodityCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final apmc = context.read<ApmcProvider>();
      final district = context.read<AuthProvider>().currentUser?.district ?? '';
      if (district.isNotEmpty) {
        _districtCtrl.text = district;
        apmc.setDistrictFilter(district);
      }
      apmc.load();
    });
  }

  @override
  void dispose() {
    _districtCtrl.dispose();
    _commodityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apmc = context.watch<ApmcProvider>();
    final body = _buildBody(context, apmc);
    if (widget.embedded) return body;
    return Scaffold(appBar: AppBar(title: const Text('Mandi Prices')), body: body);
  }

  Widget _buildBody(BuildContext context, ApmcProvider apmc) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            children: [
              Autocomplete<String>(
                optionsBuilder: (value) {
                  if (value.text.isEmpty) return const Iterable<String>.empty();
                  return apmc.districtSuggestions.where(
                    (d) => d.toLowerCase().contains(value.text.toLowerCase()),
                  );
                },
                onSelected: (selection) {
                  _districtCtrl.text = selection;
                  apmc.setDistrictFilter(selection);
                },
                fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      labelText: 'Search district (e.g. Mysuru, Tumakuru…)',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      suffixIcon: controller.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                controller.clear();
                                apmc.setDistrictFilter('');
                              },
                            ),
                    ),
                    onChanged: (v) => apmc.setDistrictFilter(v),
                  );
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _commodityCtrl,
                decoration: InputDecoration(
                  labelText: 'Search commodity (e.g. Tomato, Cotton…)',
                  prefixIcon: const Icon(Icons.grass_outlined),
                  suffixIcon: _commodityCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _commodityCtrl.clear();
                            apmc.setCommodityFilter('');
                          },
                        ),
                ),
                onChanged: (v) => apmc.setCommodityFilter(v),
              ),
            ],
          ),
        ),
        if (apmc.usingFallback)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.amber.shade800),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Showing representative Karnataka mandi prices (live data.gov.in feed unavailable right now). Updated ${apmc.lastUpdatedLabel}.',
                    style: TextStyle(color: Colors.amber.shade900, fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),
        Expanded(child: _buildList(apmc)),
      ],
    );
  }

  String _commodityImage(String commodity) {
    final value = commodity.toLowerCase();
    final names = <String, String>{
      'tomato': 'tomato',
      'onion': 'onion',
      'ragi': 'ragi',
      'sugarcane': 'sugarcane',
      'paddy': 'paddy',
      'cotton': 'cotton',
      'groundnut': 'groundnut',
      'maize': 'maize',
      'arecanut': 'arecanut',
      'areca nut': 'arecanut',
      'tur ': 'tur',
      'coffee': 'coffee',
      'pepper': 'pepper',
      'banana': 'banana',
      'coconut': 'coconut',
      'soybean': 'soybean',
      'grapes': 'grapes',
      'mango': 'mango',
      'turmeric': 'turmeric',
      'sunflower': 'sunflower',
      'chana': 'chana',
      'bengal gram': 'chana',
    };
    for (final entry in names.entries) {
      if (value.contains(entry.key)) return 'asset:assets/images/mandi/${entry.value}.png';
    }
    return '';
  }

  void _showRecord(BuildContext context, dynamic record) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(record.commodity),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_commodityImage(record.commodity).isNotEmpty)
              SizedBox(height: 150, width: 220, child: NetworkImageBox(url: _commodityImage(record.commodity))),
            const SizedBox(height: 10),
            Text('${record.market}, ${record.district}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Min ₹${record.minPrice}  •  Modal ₹${record.modalPrice}  •  Max ₹${record.maxPrice} per quintal'),
            const SizedBox(height: 10),
            Text('Source: ${context.read<ApmcProvider>().usingFallback ? 'Bundled Karnataka fallback dataset' : 'Government data.gov.in live feed'}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildList(ApmcProvider apmc) {
    if (apmc.status == ApmcLoadStatus.loading || apmc.status == ApmcLoadStatus.idle) {
      return const LoadingView(message: 'Fetching latest mandi prices…');
    }
    final list = apmc.filtered;
    if (list.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No matching mandi records',
        subtitle: 'Try a different district or commodity name.',
      );
    }
    return RefreshIndicator(
      onRefresh: apmc.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final r = list[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _showRecord(context, r),
              child: Padding(
                padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(r.commodity, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('₹${r.modalPrice}/qtl', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreenDark, fontSize: 12.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${r.market}, ${r.district}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _priceTag('Min', r.minPrice),
                      const SizedBox(width: 10),
                      _priceTag('Max', r.maxPrice),
                      const SizedBox(width: 10),
                      _priceTag('Modal', r.modalPrice, highlight: true),
                    ],
                  ),
                ],
              ),
            ),
            ),
          );
        },
      ),
    );
  }

  Widget _priceTag(String label, String value, {bool highlight = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500)),
          Text(
            '₹$value',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primaryGreenDark : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
