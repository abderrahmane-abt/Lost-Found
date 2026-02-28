import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';
import '../models/post_model.dart';
import '../theme/app_theme.dart';
import 'user_avatar.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onTap;

  const PostCard({super.key, required this.post, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<UserProvider>().currentUser?.isAdmin ?? false;
    final hasImage = (post.imageUrl != null && post.imageUrl!.isNotEmpty) ||
        (post.localImagePath != null && post.localImagePath!.isNotEmpty);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: hasImage
          ? _ImagePostCard(post: post, onTap: onTap, isAdmin: isAdmin)
          : _TextPostCard(post: post, onTap: onTap, isAdmin: isAdmin),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// IMAGE CARD
// ─────────────────────────────────────────────────────────────────────────────

class _ImagePostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onTap;
  final bool isAdmin;
  const _ImagePostCard(
      {required this.post, required this.onTap, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLost = post.type == PostType.lost;

    ImageProvider? imageProvider;
    if (post.imageUrl != null && post.imageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(post.imageUrl!);
    } else if (post.localImagePath != null && post.localImagePath!.isNotEmpty) {
      imageProvider = FileImage(File(post.localImagePath!));
    }

    return Material(
      color: isDark ? AppColors.cardDark : AppColors.card,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.dividerDark : AppColors.divider,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image Section ──────────────────────────────────────────────
              if (imageProvider != null)
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Image
                      Image(
                        image: imageProvider,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _ImagePlaceholder(isDark: isDark),
                      ),
                      // Gradient scrim — bottom fade for legibility
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 80,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.45),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Top: Pending badge + Admin menu
                      Positioned(
                        top: 12,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            _TypePill(isLost: isLost),
                            const Spacer(),
                            if (post.status == PostStatus.pending)
                              _PendingPill(),
                            if (isAdmin) _AdminMenu(post: post),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Content Section ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      post.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Description
                    Text(
                      post.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondary,
                            height: 1.5,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    // Location pill
                    _LocationChip(post: post, isDark: isDark),
                    const SizedBox(height: 12),
                    Divider(
                        height: 1,
                        color: isDark
                            ? AppColors.dividerDark
                            : AppColors.divider),
                    const SizedBox(height: 10),
                    // Footer
                    _CardFooter(post: post, isDark: isDark),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TEXT-ONLY CARD
// ─────────────────────────────────────────────────────────────────────────────

class _TextPostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onTap;
  final bool isAdmin;
  const _TextPostCard(
      {required this.post, required this.onTap, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLost = post.type == PostType.lost;
    final accentColor = isLost ? AppColors.lost : AppColors.found;

    return Material(
      color: isDark ? AppColors.cardDark : AppColors.card,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.dividerDark : AppColors.divider,
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Colored left accent bar
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                    ),
                  ),
                ),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top row: type pill + pending + admin menu
                        Row(
                          children: [
                            _TypePill(isLost: isLost),
                            const SizedBox(width: 8),
                            if (post.status == PostStatus.pending)
                              _PendingPill(),
                            const Spacer(),
                            if (isAdmin) _AdminMenu(post: post),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Title
                        Text(
                          post.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        // Description
                        Text(
                          post.description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondary,
                                height: 1.5,
                              ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        // Location
                        _LocationChip(post: post, isDark: isDark),
                        const SizedBox(height: 12),
                        Divider(
                            height: 1,
                            color: isDark
                                ? AppColors.dividerDark
                                : AppColors.divider),
                        const SizedBox(height: 10),
                        _CardFooter(post: post, isDark: isDark),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _TypePill extends StatelessWidget {
  final bool isLost;
  const _TypePill({required this.isLost});

  @override
  Widget build(BuildContext context) {
    final bgColor = isLost ? AppColors.lost : AppColors.found;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLost ? Icons.search_rounded : Icons.check_circle_rounded,
            size: 11,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            isLost ? 'PERDU' : 'TROUVÉ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.pendingMuted,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.pending.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 10, color: AppColors.pending),
          const SizedBox(width: 3),
          Text(
            'EN ATTENTE',
            style: TextStyle(
              color: AppColors.pending,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationChip extends StatelessWidget {
  final PostModel post;
  final bool isDark;
  const _LocationChip({required this.post, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.place_rounded,
          size: 13,
          color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiary,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            post.locationLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _CardFooter extends StatelessWidget {
  final PostModel post;
  final bool isDark;
  const _CardFooter({required this.post, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        UserAvatar(user: post.author, radius: 13),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            post.author.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _TimeAgo(timestamp: post.timestamp, isDark: isDark),
      ],
    );
  }
}

class _AdminMenu extends StatelessWidget {
  final PostModel post;
  const _AdminMenu({required this.post});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 32,
      height: 32,
      child: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'remove') {
            context.read<PostProvider>().removePost(post.id);
          }
        },
        padding: EdgeInsets.zero,
        icon: Icon(
          Icons.more_horiz_rounded,
          size: 20,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: isDark ? AppColors.surfaceElevatedDark : AppColors.surface,
        itemBuilder: (BuildContext context) => [
          PopupMenuItem<String>(
            value: 'remove',
            child: Row(
              children: const [
                Icon(Icons.delete_outline_rounded,
                    size: 18, color: AppColors.lost),
                SizedBox(width: 10),
                Text('Supprimer',
                    style: TextStyle(color: AppColors.lost, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final bool isDark;
  const _ImagePlaceholder({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceElevated,
      child: Center(
        child: Icon(
          Icons.image_rounded,
          size: 36,
          color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiary,
        ),
      ),
    );
  }
}

class _TimeAgo extends StatelessWidget {
  final DateTime timestamp;
  final bool isDark;
  const _TimeAgo({required this.timestamp, required this.isDark});

  String _format() {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return "À l'instant";
    if (diff.inMinutes < 60) return '${diff.inMinutes}min';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays == 1) return 'Hier';
    return '${diff.inDays}j';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _format(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiary,
      ),
    );
  }
}
