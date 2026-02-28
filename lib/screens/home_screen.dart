import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    return [
      const FeedPage(),
      const ChatsListScreen(),
      const MyPostsScreen(),
      if (isAdmin) const ModerationScreen(),
    ];
  }

  void _onItemTapped(int index) {
    final userProvider = context.read<UserProvider>();
    if ((index == 1 || index == 2) && !userProvider.isLoggedIn) {
      _showLoginPrompt(context);
      return;
    }
    setState(() => _selectedIndex = index);
    HapticFeedback.selectionClick();
  }

  void _showLoginPrompt(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _LoginDialog(),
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
        activeIcon: Icon(Icons.home_rounded),
        label: 'Accueil',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.chat_bubble_outline_rounded),
        activeIcon: Icon(Icons.chat_bubble_rounded),
        label: 'Messages',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.bookmark_border_rounded),
        activeIcon: Icon(Icons.bookmark_rounded),
        label: 'Mes posts',
      ),
      if (isAdmin)
        const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings_outlined),
          activeIcon: Icon(Icons.admin_panel_settings_rounded),
          label: 'Modération',
        ),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: _buildAppBar(context, userProvider, isDark),
      body: IndexedStack(
        index: _selectedIndex,
        children: _getPages(isAdmin),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.dividerDark : AppColors.divider,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: navBarItems,
        ),
      ),
      floatingActionButton: _buildFAB(context, userProvider),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, UserProvider userProvider, bool isDark) {
    return AppBar(
      toolbarHeight: 62,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.manage_search_rounded,
                size: 20, color: Colors.white),
          ),
          const SizedBox(width: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'LOST ',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
                const TextSpan(
                  text: '&',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
                TextSpan(
                  text: ' FOUND',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (userProvider.isLoggedIn)
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      notifProvider.unreadCount > 0
                          ? Icons.notifications_rounded
                          : Icons.notifications_outlined,
                      color: notifProvider.unreadCount > 0
                          ? AppColors.primary
                          : null,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NotificationsScreen()),
                    ),
                  ),
                  if (notifProvider.unreadCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.lost,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () {
              if (userProvider.isLoggedIn) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()));
              } else {
                _showLoginPrompt(context);
              }
            },
            child: userProvider.isLoggedIn && userProvider.currentUser != null
                ? UserAvatar(user: userProvider.currentUser!, radius: 17)
                : Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.surfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.border,
                      ),
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondary,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFAB(BuildContext context, UserProvider userProvider) {
    return FloatingActionButton.extended(
      onPressed: () async {
        if (!userProvider.isLoggedIn) {
          _showLoginPrompt(context);
          return;
        }
        final postCreated = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
        );
        if (postCreated == true && mounted) {
          _showSuccessBanner(context);
        }
      },
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 3,
      icon: const Icon(Icons.add_rounded, size: 20),
      label: const Text(
        'Publier',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  void _showSuccessBanner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
        content: const Text(
          'Votre annonce est en attente d\'approbation.',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        leading: const Icon(Icons.schedule_rounded,
            color: AppColors.pending, size: 20),
        backgroundColor: isDark ? AppColors.cardDark : AppColors.pendingLight,
        dividerColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: () =>
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
      }
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LOGIN DIALOG
// ─────────────────────────────────────────────────────────────────────────────

class _LoginDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Connexion requise',
          style: TextStyle(fontWeight: FontWeight.w700)),
      content: const Text(
          'Connectez-vous pour accéder à cette fonctionnalité.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginScreen()));
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Se connecter'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FEED PAGE
// ─────────────────────────────────────────────────────────────────────────────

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
  bool _isSearchFocused = false;
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      if (_searchQuery != _searchController.text) {
        setState(() => _searchQuery = _searchController.text);
      }
    });
    _searchFocusNode.addListener(() {
      setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // ── Search Bar ─────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isSearchFocused
                    ? AppColors.primary
                    : (isDark ? AppColors.borderDark : AppColors.border),
                width: _isSearchFocused ? 2 : 1,
              ),
            ),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Rechercher un objet perdu ou trouvé…',
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiary,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 14, right: 10),
                  child: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: _isSearchFocused
                        ? AppColors.primary
                        : (isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiary),
                  ),
                ),
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded,
                            size: 18,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          _searchFocusNode.unfocus();
                        },
                      )
                    : null,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 0, vertical: 14),
              ),
            ),
          ),
        ),

        // ── Tab Bar ────────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceElevatedDark
                  : AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Tous'),
                Tab(text: 'Perdus'),
                Tab(text: 'Trouvés'),
              ],
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              labelColor: AppColors.primary,
              unselectedLabelColor:
                  isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              indicator: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                ),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(4),
              dividerColor: Colors.transparent,
              splashBorderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // ── Feed ───────────────────────────────────────────────────────────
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

class _FeedList extends StatelessWidget {
  final _FeedFilter filter;
  final String searchQuery;

  const _FeedList({required this.filter, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    List<PostModel> posts = context.watch<PostProvider>().approvedPosts;

    switch (filter) {
      case _FeedFilter.lost:
        posts = posts.where((p) => p.type == PostType.lost).toList();
        break;
      case _FeedFilter.found:
        posts = posts.where((p) => p.type == PostType.found).toList();
        break;
      case _FeedFilter.all:
        break;
    }

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      posts = posts
          .where((p) =>
              p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q))
          .toList();
    }

    if (posts.isEmpty) {
      return _EmptyFeed(
          filter: filter, isSearching: searchQuery.isNotEmpty);
    }

    return RefreshIndicator(
      color: AppColors.primary,
      displacement: 20,
      onRefresh: () async {},
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 100),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return PostCard(
            post: post,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PostDetailScreen(post: post),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// EMPTY STATE
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyFeed extends StatelessWidget {
  final _FeedFilter filter;
  final bool isSearching;
  const _EmptyFeed({required this.filter, this.isSearching = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor =
        isDark ? AppColors.textTertiaryDark : AppColors.textTertiary;
    final bgColor = isDark ? AppColors.surfaceElevatedDark : AppColors.divider;

    IconData icon;
    String title;
    String subtitle;

    if (isSearching) {
      icon = Icons.search_off_rounded;
      title = 'Aucun résultat';
      subtitle = 'Essayez un autre terme de recherche.';
    } else if (filter == _FeedFilter.lost) {
      icon = Icons.search_off_rounded;
      title = 'Aucun objet perdu';
      subtitle = 'Aucune annonce "perdu" pour le moment.';
    } else if (filter == _FeedFilter.found) {
      icon = Icons.check_circle_outline_rounded;
      title = 'Aucun objet trouvé';
      subtitle = 'Aucune annonce "trouvé" pour le moment.';
    } else {
      icon = Icons.inbox_outlined;
      title = 'Aucune publication';
      subtitle = 'Soyez le premier à publier une annonce !';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: iconColor),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
