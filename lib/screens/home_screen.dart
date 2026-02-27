import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/theme_provider.dart';
import '../models/post_model.dart';
import '../theme/app_theme.dart';
import '../widgets/post_card.dart';
import '../widgets/user_avatar.dart';
import 'create_post_screen.dart';
import 'chats_list_screen.dart';
import 'post_detail_screen.dart';
import 'my_posts_screen.dart';
import 'login_screen.dart';
import 'moderation_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  List<Widget> _getPages(bool isAdmin) {
    final pages = [
      const FeedPage(),
      const ChatsListScreen(),
      const MyPostsScreen(),
    ];
    if (isAdmin) {
      pages.add(const ModerationScreen());
    }
    return pages;
  }

  void _onItemTapped(int index) {
    final userProvider = context.read<UserProvider>();
    // Prevent navigating to protected tabs if not logged in
    if ((index == 1 || index == 2) &&
        !userProvider.isLoggedIn) {
      _showLoginPrompt(context);
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  void _showLoginPrompt(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Login Required'),
          content: const Text('You need to be logged in to access this feature.'),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userProvider = context.watch<UserProvider>();
    final isAdmin = userProvider.currentUser?.isAdmin ?? false;

    final navBarItems = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Home',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.chat_bubble_outline),
        activeIcon: Icon(Icons.chat_bubble),
        label: 'Chats',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.list_alt_outlined),
        activeIcon: Icon(Icons.list_alt),
        label: 'My Posts',
      ),
      if (isAdmin)
        const BottomNavigationBarItem(
          icon: Icon(Icons.rule_folder_outlined),
          activeIcon: Icon(Icons.rule_folder),
          label: 'Requests',
        ),
    ];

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
          if (userProvider.isLoggedIn)
            Consumer<NotificationProvider>(
              builder: (context, notificationProvider, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                    ),
                    if (notificationProvider.unreadCount > 0)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: Text(notificationProvider.unreadCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 8)),
                        ),
                      ),
                  ],
                );
              },
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                if (userProvider.isLoggedIn) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                } else {
                  _showLoginPrompt(context);
                }
              },
              child: CircleAvatar(
                radius: 16,
                backgroundColor: isDark ? AppColors.cardDark : AppColors.surface,
                child: userProvider.isLoggedIn && userProvider.currentUser != null
                    ? UserAvatar(user: userProvider.currentUser!, radius: 16)
                    : Icon(Icons.person_outline, size: 20, color: isDark ? Colors.white70 : Colors.black54),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _getPages(isAdmin),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: navBarItems,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (context.read<UserProvider>().isLoggedIn) {
            final postCreated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => const CreatePostScreen()),
            );

            if (postCreated == true && mounted) {
              ScaffoldMessenger.of(context).showMaterialBanner(
                MaterialBanner(
                  padding: const EdgeInsets.all(16),
                  content: const Text('Your post is pending approval and will be live shortly.'),
                  leading: Icon(Icons.hourglass_top_rounded, color: AppColors.pending),
                  backgroundColor: AppColors.pendingLight,
                  actions: [
                    TextButton(
                      onPressed: () => ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
                      child: const Text('DISMISS'),
                    ),
                  ],
                ),
              );
              Future.delayed(const Duration(seconds: 5), () {
                if (mounted) ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              });
            }
          } else {
            _showLoginPrompt(context);
          }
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

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      if (_searchQuery != _searchController.text) {
        setState(() {
          _searchQuery = _searchController.text;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by title or description...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => _searchController.clear(),
                    )
                  : null,
            ),
          ),
        ),
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: '🔴 Perdus'),
            Tab(text: '🟢 Trouvés')
          ],
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontSize: 13),
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _FeedList(filter: _FeedFilter.all, searchQuery: _searchQuery),
              _FeedList(filter: _FeedFilter.lost, searchQuery: _searchQuery),
              _FeedList(filter: _FeedFilter.found, searchQuery: _searchQuery),
            ],
          ),
        ),
      ],
    );
  }
}

enum _FeedFilter { all, lost, found }

class _FeedList extends StatefulWidget {
  final _FeedFilter filter;
  final String searchQuery;

  const _FeedList({required this.filter, required this.searchQuery});

  @override
  State<_FeedList> createState() => _FeedListState();
}

class _FeedListState extends State<_FeedList> {
  @override
  Widget build(BuildContext context) {
    final approved = context.watch<PostProvider>().approvedPosts;

    List<PostModel> posts = approved;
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

    if (widget.searchQuery.isNotEmpty) {
      final query = widget.searchQuery.toLowerCase();
      posts = posts.where((post) {
        return post.title.toLowerCase().contains(query) ||
            post.description.toLowerCase().contains(query);
      }).toList();
    }

    if (posts.isEmpty) {
      return _EmptyFeed(
          filter: widget.filter, isSearching: widget.searchQuery.isNotEmpty);
    }

    return RefreshIndicator(
      onRefresh: () async {},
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
  }
}

class _EmptyFeed extends StatelessWidget {
  final _FeedFilter filter;
  final bool isSearching;

  const _EmptyFeed({required this.filter, this.isSearching = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSearching) ...[
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color:
                  isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                'No Results Found',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color:
                      isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try a different search term.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ] else ...[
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
                color:
                    isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Soyez le premier à publier une annonce !',
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            ]
          ],
        ),
      ),
    );
  }
}
