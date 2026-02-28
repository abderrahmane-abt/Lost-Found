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
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Connexion requise',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Connectez-vous pour contacter cet utilisateur.'),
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
      ),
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
        SnackBar(
          content: const Text('Vous ne pouvez pas vous contacter vous-même.'),
          backgroundColor: AppColors.textPrimary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    final thread = context.read<ChatProvider>().getOrCreateChatThread(
          post: post,
          currentUser: userProvider.currentUser!,
          postAuthor: post.author,
        );
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ChatScreen(thread: thread)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = context.watch<UserProvider>().currentUser;
    final isMyPost = currentUser?.id == post.author.id;
    final isLost = post.type == PostType.lost;
    final accentColor = isLost ? AppColors.lost : AppColors.found;
    final ctaText = isLost ? "Je l'ai trouvé !" : "C'est mon objet !";

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Hero App Bar ─────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: post.imageUrl != null ? 300.0 : 100.0,
            pinned: true,
            stretch: true,
            backgroundColor:
                isDark ? AppColors.backgroundDark : AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                radius: 18,
                backgroundColor:
                    isDark ? AppColors.cardDark : AppColors.card,
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_rounded,
                    size: 16,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: const EdgeInsets.only(left: 4),
                ),
              ),
            ),
            flexibleSpace: post.imageUrl != null
                ? FlexibleSpaceBar(
                    stretchModes: const [
                      StretchMode.zoomBackground,
                      StretchMode.blurBackground,
                    ],
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'post_image_${post.id}',
                          child: CachedNetworkImage(
                            imageUrl: post.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: isDark
                                  ? AppColors.surfaceElevatedDark
                                  : AppColors.surfaceElevated,
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: isDark
                                  ? AppColors.surfaceElevatedDark
                                  : AppColors.surfaceElevated,
                              child: const Center(
                                child: Icon(Icons.image_rounded,
                                    size: 48, color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                        // Bottom scrim
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          height: 100,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  (isDark ? AppColors.backgroundDark : AppColors.background).withOpacity(0.9),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Type badge
                        Positioned(
                          bottom: 20,
                          left: 20,
                          child: _TypeChip(isLost: isLost, accentColor: accentColor),
                        ),
                      ],
                    ),
                  )
                : null,
          ),

          // ── Content ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // If no image, show type chip here
                  if (post.imageUrl == null) ...[
                    _TypeChip(isLost: isLost, accentColor: accentColor),
                    const SizedBox(height: 16),
                  ],

                  // Title + timestamp row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          post.title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          timeago.format(post.timestamp, locale: 'fr'),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Author card
                  _AuthorCard(post: post, isDark: isDark),
                  const SizedBox(height: 20),

                  // Location card
                  _InfoSection(
                    icon: Icons.place_rounded,
                    iconColor: AppColors.primary,
                    title: 'Lieu',
                    child: Text(
                      post.locationLabel,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description card
                  _InfoSection(
                    icon: Icons.article_rounded,
                    iconColor: AppColors.primary,
                    title: 'Description',
                    child: Text(
                      post.description,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.65,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondary,
                          ),
                    ),
                  ),

                  // Contact info if present
                  if (post.contactInfo != null &&
                      post.contactInfo!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _InfoSection(
                      icon: Icons.phone_rounded,
                      iconColor: AppColors.found,
                      title: 'Contact',
                      child: Text(
                        post.contactInfo!,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom CTA ───────────────────────────────────────────────────────
      bottomNavigationBar: !isMyPost
          ? Container(
              padding: EdgeInsets.fromLTRB(
                  20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surface,
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColors.dividerDark : AppColors.divider,
                  ),
                ),
              ),
              child: ElevatedButton.icon(
                onPressed: () => _startChat(context),
                icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                label: Text(ctaText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  minimumSize: const Size(double.infinity, 52),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            )
          : null,
    );
  }
}

class _TypeChip extends StatelessWidget {
  final bool isLost;
  final Color accentColor;
  const _TypeChip({required this.isLost, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLost ? Icons.search_rounded : Icons.check_circle_rounded,
            size: 13,
            color: Colors.white,
          ),
          const SizedBox(width: 5),
          Text(
            isLost ? 'PERDU' : 'TROUVÉ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthorCard extends StatelessWidget {
  final PostModel post;
  final bool isDark;
  const _AuthorCard({required this.post, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          UserAvatar(user: post.author, radius: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.author.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${post.author.department} · ${post.author.year}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;
  const _InfoSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 7),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: iconColor,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
