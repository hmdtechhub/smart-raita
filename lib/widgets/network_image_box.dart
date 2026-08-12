import 'package:flutter/material.dart';

/// Displays bundled, verified-topic illustrations or remote images with a
/// safe loading/error state. `asset:` URLs are used for the catalog so a
/// random stock-photo service can never return a mismatched object.
class NetworkImageBox extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  const NetworkImageBox({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(12);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: height,
        width: width,
        child: url.isEmpty
            ? _placeholder()
            : url.startsWith('asset:')
                ? Image.asset(
                    url.substring(6),
                    height: height,
                    width: width,
                    fit: fit,
                    errorBuilder: (context, error, stackTrace) => _placeholder(),
                  )
                : Image.network(
                    url,
                    height: height,
                    width: width,
                    fit: fit,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: const Color(0xFFEFEBE0),
                        alignment: Alignment.center,
                        child: const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => _placeholder(),
                  ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFEFEBE0),
      alignment: Alignment.center,
      child: const Icon(Icons.eco_outlined, color: Color(0xFF8D6E63), size: 32),
    );
  }
}
