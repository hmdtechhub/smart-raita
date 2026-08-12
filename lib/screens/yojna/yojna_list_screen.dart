import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/yojna_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/network_image_box.dart';
import 'yojna_detail_screen.dart';

class YojnaListScreen extends StatefulWidget {
  const YojnaListScreen({super.key});

  @override
  State<YojnaListScreen> createState() => _YojnaListScreenState();
}

class _YojnaListScreenState extends State<YojnaListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<YojnaProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final yojna = context.watch<YojnaProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Krishi Yojna')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: yojna.all.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final y = yojna.all[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => YojnaDetailScreen(name: y.name))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(aspectRatio: 2.2, child: NetworkImageBox(url: y.imageUrl, borderRadius: BorderRadius.zero)),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(y.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 6),
                        Text(y.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5, height: 1.4)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.account_balance_outlined, size: 14, color: AppColors.accentBrown),
                            const SizedBox(width: 6),
                            Expanded(child: Text(y.ministry, style: const TextStyle(fontSize: 11, color: AppColors.accentBrown, fontWeight: FontWeight.w600))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
