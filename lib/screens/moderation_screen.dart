import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';

class ModerationScreen extends StatefulWidget {
  const ModerationScreen({super.key});

  static const routeName = '/moderation';

  @override
  State<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends State<ModerationScreen> {
  late Future<List<PostModel>> _pendingPostsFuture;

  @override
  void initState() {
    super.initState();
    _pendingPostsFuture = context.read<PostProvider>().fetchPendingPosts();
  }

  Future<void> _updatePostStatus(String postId, String newStatus) async {
    try {
      await context.read<PostProvider>().updatePostStatus(postId, newStatus);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Post has been ${newStatus.toLowerCase()}.'),
          backgroundColor: newStatus == 'approved' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        ),
      );

      // Refresh the list by re-triggering the FutureBuilder
      setState(() {
        _pendingPostsFuture = context.read<PostProvider>().fetchPendingPosts();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating post: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final cardColor = isDarkMode ? const Color(0xFF1E293B) : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Moderation'),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<PostModel>>(
        future: _pendingPostsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Failed to load posts: ${snapshot.error}'));
          }
          final posts = snapshot.data;
          if (posts == null || posts.isEmpty) {
            return const Center(
              child: Text(
                'No pending posts to review.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              final postId = post.id;
              final postTitle = post.title;
              final postDescription = post.description;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16.0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                color: cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        postTitle,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        postDescription,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            onPressed: () => _updatePostStatus(postId, 'declined'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEF4444), // Lost (Red)
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                            ),
                            child: const Text('Decline'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () => _updatePostStatus(postId, 'approved'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981), // Found (Green)
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                            ),
                            child: const Text('Approve'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}