import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/yojna_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/network_image_box.dart';

class YojnaDetailScreen extends StatelessWidget {
  final String name;

  const YojnaDetailScreen({
    super.key,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final yojna = context.watch<YojnaProvider>().byName(name);

    if (yojna == null) {
      return const Scaffold(
        body: Center(
          child: Text('Scheme not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheme Details'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Keep the content comfortable on large Web screens.
          final bool isDesktop = constraints.maxWidth >= 900;

          final double contentWidth = isDesktop
              ? 900
              : constraints.maxWidth;

          // Smaller image height on mobile, slightly larger on desktop.
          final double imageHeight = isDesktop ? 240 : 180;

          return Center(
            child: SizedBox(
              width: contentWidth,
              child: ListView(
                padding: EdgeInsets.only(
                  left: isDesktop ? 24 : 14,
                  right: isDesktop ? 24 : 14,
                  bottom: 24,
                  top: 12,
                ),
                children: [
                  // Scheme image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: double.infinity,
                      height: imageHeight,
                      child: NetworkImageBox(
                        url: yojna.imageUrl,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Scheme name
                  Text(
                    yojna.name,
                    style: TextStyle(
                      fontSize: isDesktop ? 24 : 20,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Ministry
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.account_balance_outlined,
                        size: 16,
                        color: AppColors.accentBrown,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          yojna.ministry,
                          style: const TextStyle(
                            color: AppColors.accentBrown,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Description
                  _sectionTitle(
                    Icons.info_outline,
                    'About this scheme',
                  ),

                  const SizedBox(height: 8),

                  Text(
                    yojna.description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Eligibility
                  _infoCard(
                    Icons.how_to_reg_outlined,
                    'Who is eligible',
                    yojna.eligibility,
                  ),

                  const SizedBox(height: 12),

                  // Benefits
                  _infoCard(
                    Icons.card_giftcard_outlined,
                    'Benefits',
                    yojna.benefits,
                  ),

                  const SizedBox(height: 12),

                  // Application guide
                  _infoCard(
                    Icons.checklist_rtl_rounded,
                    'How to apply — step by step',
                    yojna.howToApply,
                    isGuide: true,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(
    IconData icon,
    String title,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: AppColors.primaryGreenDark,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _infoCard(
    IconData icon,
    String title,
    String body, {
    bool isGuide = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.sandBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 18,
                color: AppColors.primaryGreenDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            body,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
            ),
          ),

          if (isGuide) ...[
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    size: 15,
                    color: AppColors.amberAccent,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Keep your Aadhaar, land records and bank passbook ready before you start the application.',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.4,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}