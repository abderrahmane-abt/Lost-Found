import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lost_found_estsb/screens/moderation_screen.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';
import '../providers/theme_provider.dart';
import '../models/post_model.dart';
import '../theme/app_theme.dart';
import '../widgets/post_card.dart';
import '../widgets/user_avatar.dart';
import 'create_post_screen.dart';
import 'post_detail_screen.dart';
import 'my_posts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() => _selectedIndex = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userProvider = context.watch<UserProvider>();
    final themeProvider = context.read<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.manage_search_rounded,
                  size: 18, color: Colors.white),
            ),
            const SizedBox(width: 8),
            const Text(
              'LOST & FOUND',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: themeProvider.toggleTheme,
          ),
          if (userProvider.isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: () =>
                  Navigator.pushNamed(context, ModerationScreen.routeName),
            ),
          if (userProvider.currentUser != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MyPostsScreen())),
                child:
                    UserAvatar(user: userProvider.currentUser!, radius: 16),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: '🔴 Perdus'),
            Tab(text: '🟢 Trouvés'),
          ],
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontSize: 13),
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _FeedList(filter: _FeedFilter.all),
          _FeedList(filter: _FeedFilter.lost),
          _FeedList(filter: _FeedFilter.found),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePostScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Publier',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

enum _FeedFilter { all, lost, found }

class _FeedList extends StatefulWidget {
  final _FeedFilter filter;

  const _FeedList({required this.filter});

  @override
  State<_FeedList> createState() => _FeedListState();
}

class _FeedListState extends State<_FeedList> {
  late Future<List<PostModel>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  void _loadPosts() {
    _postsFuture = context.read<PostProvider>().fetchApprovedPosts();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PostModel>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        List<PostModel> posts = snapshot.data ?? [];
        switch (widget.filter) {
          case _FeedFilter.lost:
            posts = posts.where((p) => p.type == PostType.lost).toList();
            break;
          case _FeedFilter.found:
            posts = posts.where((p) => p.type == PostType.found).toList();
            break;
          case _FeedFilter.all:
            break;
        }

        if (posts.isEmpty) {
          return _EmptyFeed(filter: widget.filter);
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.primary,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return PostCard(
                post: post,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailScreen(post: post),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  final _FeedFilter filter;

  const _EmptyFeed({required this.filter});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              filter == _FeedFilter.lost
                  ? Icons.search_off_rounded
                  : filter == _FeedFilter.found
                      ? Icons.check_circle_outline_rounded
                      : Icons.inbox_outlined,
              size: 64,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune publication',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Soyez le premier à publier une annonce !',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
