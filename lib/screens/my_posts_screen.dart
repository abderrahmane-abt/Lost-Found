import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/post_card.dart';
import 'post_detail_screen.dart';

class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('User not found.')),
      );
    }

    return Builder(
        builder: (context) {
          final myPosts = context.watch<PostProvider>().postsByUser(user.id);

          if (myPosts.isEmpty) {
            return const Center(
              child: Text(
                'Vous n\'avez encore rien publié.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final pendingPosts =
              myPosts.where((p) => p.status == PostStatus.pending).toList();
          final otherPosts =
              myPosts.where((p) => p.status != PostStatus.pending).toList();

          return RefreshIndicator(
            onRefresh: () async {},
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                if (pendingPosts.isNotEmpty) ...[
                  const Text('En attente d\'approbation',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...pendingPosts.map(
                    (post) => PostCard(
                      post: post,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PostDetailScreen(post: post),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                if (otherPosts.isNotEmpty) ...[
                  const Text('Publications approuvées',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...otherPosts.map(
                    (post) => PostCard(
                      post: post,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PostDetailScreen(post: post),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      );
  }
}