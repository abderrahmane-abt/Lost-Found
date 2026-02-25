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
  late Future<List<PostModel>> _myPostsFuture;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  void _loadPosts() {
    final user = context.read<UserProvider>().currentUser;
    if (user != null) {
      _myPostsFuture = context.read<PostProvider>().getPostsByUser(user.id);
    } else {
      // If user is somehow null, return an empty list future.
      _myPostsFuture = Future.value([]);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _loadPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('User not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Publications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () {
              context.read<UserProvider>().logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: FutureBuilder<List<PostModel>>(
        future: _myPostsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final myPosts = snapshot.data ?? [];

          if (myPosts.isEmpty) {
            return const Center(
              child: Text(
                'Vous n\'avez encore rien publié.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // FIX: Operate on the resolved list of posts
          final pendingPosts = myPosts.where((p) => p.status == PostStatus.pending).toList();
          final otherPosts = myPosts.where((p) => p.status != PostStatus.pending).toList();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                if (pendingPosts.isNotEmpty) ...[
                  const Text('En attente d\'approbation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...pendingPosts.map((post) => PostCard(
                        post: post,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PostDetailScreen(post: post))),
                      )),
                  const SizedBox(height: 24),
                ],
                if (otherPosts.isNotEmpty) ...[
                  const Text('Publications approuvées', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...otherPosts.map((post) => PostCard(
                        post: post,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PostDetailScreen(post: post))),
                      )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}