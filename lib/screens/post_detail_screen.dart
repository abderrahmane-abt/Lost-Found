import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/post_model.dart';
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/user_avatar.dart';
import 'chat_screen.dart';
import 'login_screen.dart';

class PostDetailScreen extends StatelessWidget {
  final PostModel post;
  const PostDetailScreen({super.key, required this.post});

  void _showLoginPrompt(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Login Required'),
          content: const Text('You need to be logged in to contact the user.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Log In'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
            ),
          ],
        );
      },
    );
  }

  void _startChat(BuildContext context) {
    final userProvider = context.read<UserProvider>();
    if (!userProvider.isLoggedIn) {
      _showLoginPrompt(context);
      return;
    }

    if (userProvider.currentUser!.id == post.author.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You cannot start a chat with yourself.')),
      );
      return;
    }

    final chatProvider = context.read<ChatProvider>();
    final thread = chatProvider.getOrCreateChatThread(
      post: post,
      currentUser: userProvider.currentUser!,
      postAuthor: post.author,
    );

    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChatScreen(thread: thread),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = context.watch<UserProvider>().currentUser;
    final isMyPost = currentUser?.id == post.author.id;
    final ctaText = post.type == PostType.found ? "C'est mon objet !" : "Je l'ai trouvé !";

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                post.title,
                style: const TextStyle(shadows: [Shadow(blurRadius: 8)]),
              ),
              background: post.imageUrl != null
                  ? Hero(
                      tag: 'post_image_${post.id}',
                      child: CachedNetworkImage(
                        imageUrl: post.imageUrl!,
                        fit: BoxFit.cover,
                        color: Colors.black.withOpacity(0.3),
                        colorBlendMode: BlendMode.darken,
                        placeholder: (context, url) => Container(color: Colors.grey[300]),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      ),
                    )
                  : Container(color: Colors.grey),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Post Type and Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(post.typeLabel),
                        backgroundColor: post.type == PostType.lost ? AppColors.lostLight : AppColors.foundLight,
                        labelStyle: TextStyle(
                          color: post.type == PostType.lost ? AppColors.lostDark : AppColors.foundDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        timeago.format(post.timestamp),
                        style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Title
                  Text(post.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  // Author info
                  ListTile(
                    leading: UserAvatar(user: post.author, radius: 24),
                    title: Text(post.author.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${post.author.department} • ${post.author.year}'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const Divider(height: 32),
                  // Description
                  Text('Description', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(post.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
                  const SizedBox(height: 24),
                  // Location
                  Text('Lieu', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 18, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(post.locationLabel, style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: !isMyPost
          ? Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
                onPressed: () => _startChat(context),
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(ctaText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: post.type == PostType.found ? AppColors.found : AppColors.primary,
                ),
              ),
            )
          : null,
    );
  }
}