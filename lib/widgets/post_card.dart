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

    if (hasImage) {
      return _buildImageCard(context, post, onTap, isAdmin);
    } else {
      return _buildTextOnlyCard(context, post, onTap, isAdmin);
    }
  }
}

class _TypeBadge extends StatelessWidget {
  final bool isLost;
  final Color color;
  final Color bgColor;

  const _TypeBadge({
    required this.isLost,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(102),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLost ? Icons.search_rounded : Icons.check_circle_rounded,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            isLost ? 'PERDU' : 'TROUVÉ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildImageCard(BuildContext context, PostModel post, VoidCallback? onTap, bool isAdmin) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isLost = post.type == PostType.lost;
  final color = isLost ? AppColors.lost : AppColors.found;
  final bgColor = isLost
      ? (isDark ? AppColors.lostDark : AppColors.lostLight)
      : (isDark ? AppColors.foundDark : AppColors.foundLight);

  ImageProvider? imageProvider;
  if (post.imageUrl != null && post.imageUrl!.isNotEmpty) {
    imageProvider = NetworkImage(post.imageUrl!);
  } else if (post.localImagePath != null && post.localImagePath!.isNotEmpty) {
    imageProvider = FileImage(File(post.localImagePath!));
  }

  return GestureDetector(
    onTap: onTap,
    child: Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          if (imageProvider != null)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  Image(
                    image: imageProvider,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 180,
                      color:
                          isDark ? AppColors.dividerDark : AppColors.divider,
                      child: Icon(Icons.image_outlined,
                          size: 48,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondary),
                    ),
                  ),
                  // Type badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _TypeBadge(
                        isLost: isLost, color: color, bgColor: bgColor),
                  ),
                  if (isAdmin)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'remove') {
                            context.read<PostProvider>().removePost(post.id);
                          }
                        },
                        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                          const PopupMenuItem<String>(
                            value: 'remove',
                            child: ListTile(
                              leading: Icon(Icons.delete_outline, color: AppColors.lost),
                              title: Text('Remove Post'),
                            ),
                          ),
                        ],
                        icon: const Icon(Icons.more_vert, color: Colors.white),
                        color: isDark ? AppColors.cardDark : AppColors.card,
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.status == PostStatus.pending) ...[
                  const _PendingIndicator(),
                  const SizedBox(height: 12),
                ],
                // Title
                Text(
                  post.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Description
                Text(
                  post.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),

                // Location
                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 14,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        post.locationLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Divider
                Divider(
                  height: 1,
                  color: isDark ? AppColors.dividerDark : AppColors.divider,
                ),
                const SizedBox(height: 10),

                // Footer: author + time
                Row(
                  children: [
                    UserAvatar(user: post.author, radius: 14),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        post.author.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _TimeAgo(timestamp: post.timestamp),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildTextOnlyCard(BuildContext context, PostModel post, VoidCallback? onTap, bool isAdmin) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isLost = post.type == PostType.lost;
  final color = isLost ? AppColors.lost : AppColors.found;
  final bgColor = isLost
      ? (isDark ? AppColors.lostDark : AppColors.lostLight)
      : (isDark ? AppColors.foundDark : AppColors.foundLight);

  return GestureDetector(
    onTap: onTap,
    child: Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (post.status == PostStatus.pending) ...[
              const _PendingIndicator(),
              const SizedBox(height: 12),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TypeBadge(isLost: isLost, color: color, bgColor: bgColor),
                if (isAdmin)
                  SizedBox(
                    height: 24, // to align with badge
                    child: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'remove') {
                          context.read<PostProvider>().removePost(post.id);
                        }
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'remove',
                          child: ListTile(
                            leading: Icon(Icons.delete_outline, color: AppColors.lost),
                            title: Text('Remove Post'),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              post.description,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondary,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 14,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    post.locationLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(
              height: 1,
              color: isDark ? AppColors.dividerDark : AppColors.divider,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                UserAvatar(user: post.author, radius: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    post.author.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _TimeAgo(timestamp: post.timestamp),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _PendingIndicator extends StatelessWidget {
  const _PendingIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.pendingLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_top_rounded, size: 14, color: AppColors.pending),
          const SizedBox(width: 6),
          Text(
            'Pending Approval',
            style: TextStyle(
              color: AppColors.pending,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeAgo extends StatelessWidget {
  final DateTime timestamp;

  const _TimeAgo({required this.timestamp});

  String _format() {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes}min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    if (diff.inDays == 1) return 'Hier';
    return 'Il y a ${diff.inDays}j';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      _format(),
      style: TextStyle(
        fontSize: 11,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
      ),
    );
  }
}
