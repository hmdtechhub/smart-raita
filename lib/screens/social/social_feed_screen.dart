import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/social_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/network_image_box.dart';
import 'create_post_screen.dart';

/// Replaces SocialMediaPostsFragment.
class SocialFeedScreen extends StatefulWidget {
  final bool embedded;
  const SocialFeedScreen({super.key, this.embedded = false});

  @override
  State<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends State<SocialFeedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SocialProvider>().load();
    });
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final social = context.watch<SocialProvider>();
    final user = context.watch<AuthProvider>().currentUser;

    final body = social.posts.isEmpty
        ? const EmptyState(icon: Icons.groups_outlined, title: 'No posts yet', subtitle: 'Be the first to share something with fellow farmers.')
        : RefreshIndicator(
            onRefresh: () async {},
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: social.posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final post = social.posts[i];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.lightGreen,
                              child: Text(
                                post.name.isNotEmpty ? post.name[0] : '?',
                                style: const TextStyle(color: AppColors.primaryGreenDark, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(post.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  Text(_timeAgo(post.timeStamp), style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                            const SizedBox(height: 4),
                            Text(post.description, style: const TextStyle(fontSize: 13, height: 1.45)),
                          ],
                        ),
                      ),
                      if (post.imageUrl.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        AspectRatio(aspectRatio: 1.7, child: NetworkImageBox(url: post.imageUrl.first, borderRadius: BorderRadius.zero)),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 4, 14, 6),
                        child: Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => social.toggleLike(post.id),
                              icon: Icon(
                                post.likedByMe ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
                                size: 16,
                                color: post.likedByMe ? AppColors.primaryGreen : Colors.grey.shade600,
                              ),
                              label: Text('${post.likes}', style: TextStyle(color: post.likedByMe ? AppColors.primaryGreen : Colors.grey.shade600, fontSize: 12.5)),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.chat_bubble_outline_rounded, size: 15, color: Colors.grey.shade400),
                            const SizedBox(width: 4),
                            Text('Discuss', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );

    final scaffoldBody = Stack(
      children: [
        body,
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => CreatePostScreen(userName: user?.name ?? 'Farmer', userEmail: user?.email ?? '')),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Post'),
          ),
        ),
      ],
    );

    if (widget.embedded) return scaffoldBody;
    return Scaffold(appBar: AppBar(title: const Text('Community')), body: scaffoldBody);
  }
}
