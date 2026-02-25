import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/post_model.dart';
import '../../core/constants/colors.dart';
import '../../data/services/api_service.dart';
import '../screens/home/post_comments_sheet.dart';
import '../screens/profile/profile_page.dart';
import '../screens/profile/public_profile_page.dart';
import 'network_or_asset_avatar.dart';
import 'share_bottom_sheet.dart';

class PostCard extends StatefulWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  String? _selectedReaction;
  OverlayEntry? _reactionOverlay;
  late AnimationController _overlayController;
  late AnimationController _popController;
  late AnimationController _imageController;
  bool _showFullContent = false;
  Offset _tapPosition = Offset.zero;

  final List<Map<String, dynamic>> _reactions = [
    {'emoji': '👍', 'label': 'Like', 'color': const Color(0xFF2563EB)},
    {'emoji': '❤️', 'label': 'Love', 'color': const Color(0xFFEF4444)},
    {'emoji': '😂', 'label': 'Laugh', 'color': const Color(0xFFF59E0B)},
    {'emoji': '😮', 'label': 'Wow', 'color': const Color(0xFF8B5CF6)},
    {'emoji': '😢', 'label': 'Sad', 'color': const Color(0xFF6B7280)},
    {'emoji': '😠', 'label': 'Angry', 'color': const Color(0xFFDC2626)},
  ];

  @override
  void initState() {
    super.initState();
    _overlayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _imageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _selectedReaction = widget.post.reaction;
    _imageController.forward();
  }

  @override
  void dispose() {
    _removeReactionOverlay();
    _overlayController.dispose();
    _popController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  void _removeReactionOverlay() {
    if (_reactionOverlay != null) {
      _overlayController.reverse().then((_) {
        try {
          _reactionOverlay?.remove();
        } catch (_) {}
        _reactionOverlay = null;
      });
    }
  }

  Future<void> _applyReaction(String newReaction) async {
    final String? oldReaction = _selectedReaction;

    setState(() {
      if (oldReaction == newReaction) {
        _selectedReaction = null;
      } else {
        _selectedReaction = newReaction;
      }
    });

    await _apiService.toggleReaction(widget.post.id, newReaction);

    try {
      _popController.forward(from: 0.0).then((_) => _popController.reverse());
    } catch (_) {}
  }

  void _showReactionOverlay(BuildContext context, Offset globalPosition) {
    HapticFeedback.mediumImpact();
    _removeReactionOverlay();
    _overlayController.value = 0.0;

    final overlay = Overlay.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    const double overlayWidth = 320;
    double left = globalPosition.dx - overlayWidth / 2;
    if (left < 16) left = 16;
    if (left + overlayWidth > screenWidth - 16) {
      left = screenWidth - overlayWidth - 16;
    }

    _reactionOverlay = OverlayEntry(
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _removeReactionOverlay,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            top: globalPosition.dy - 80,
            left: left,
            width: overlayWidth,
            child: Material(
              color: Colors.transparent,
              child: FadeTransition(
                opacity: _overlayController,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _overlayController,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(_reactions.length, (i) {
                        final r = _reactions[i];
                        final label = r['label'] as String;
                        final emoji = r['emoji'] as String;
                        final color = r['color'] as Color;
                        final isSelected = _selectedReaction == label;

                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: Duration(milliseconds: 300 + (i * 50)),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: child,
                            );
                          },
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              _applyReaction(label);
                              _removeReactionOverlay();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.all(isSelected ? 8 : 6),
                              decoration: BoxDecoration(
                                color: isSelected ? color.withOpacity(0.15) : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    emoji,
                                    style: TextStyle(fontSize: isSelected ? 32 : 28),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(height: 2),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(_reactionOverlay!);
    _overlayController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final contentTooLong = widget.post.content.length > 180;
    final displayContent = contentTooLong && !_showFullContent
        ? '${widget.post.content.substring(0, 180)}...'
        : widget.post.content;

    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final currentUserId = Supabase.instance.client.auth.currentUser?.id;
                if (currentUserId == null) return;

                if (widget.post.userId != currentUserId) {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PublicProfilePage(userId: widget.post.userId)));
                } else {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
                }
              },
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: NetworkOrAssetAvatar(
                      radius: 22,
                      imageUrl: widget.post.userAvatar,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.post.userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.textMain,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              widget.post.userBadge,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Text("•", style: TextStyle(color: Colors.grey, fontSize: 10)),
                            ),
                            Icon(Icons.access_time_rounded, size: 12, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              widget.post.timeAgo,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _showOptionsMenu(context);
                        },
                        customBorder: const CircleBorder(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child:
                              Icon(Icons.more_horiz_rounded, color: Colors.grey.shade700, size: 20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayContent,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.textMain,
                  ),
                ),
                if (contentTooLong)
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _showFullContent = !_showFullContent;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _showFullContent ? 'Voir moins' : 'Voir plus',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Image
          if (widget.post.imageUrl != null) ...[
            const SizedBox(height: 16),
            FadeTransition(
              opacity: _imageController,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showFullImage(context);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: Image.network(
                    widget.post.imageUrl!,
                    width: double.infinity,
                    height: 300,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 300,
                        color: Colors.grey.shade200,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 300,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(Icons.image_not_supported_rounded,
                              size: 48, color: Colors.grey),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Reactions Summary
          if (widget.post.likes > 0 || widget.post.comments > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.post.likes > 0)
                    Row(
                      children: [
                        Stack(
                          children: _reactions
                              .where((r) => (widget.post.reactionCounts[r['label']] ?? 0) > 0)
                              .take(3)
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                            final index = entry.key;
                            final r = entry.value;
                            return Padding(
                              padding: EdgeInsets.only(left: index * 18.0),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: Center(
                                  child: Text(
                                    r['emoji'] as String,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.post.likes.toString(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  if (widget.post.comments > 0)
                    Text(
                      "${widget.post.comments} commentaire${widget.post.comments > 1 ? 's' : ''}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),

          const SizedBox(height: 8),
          Divider(height: 1, color: Colors.grey.shade200),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _applyReaction('Like');
                  },
                  onLongPress: () => _showReactionOverlay(context, _tapPosition),
                  onTapDown: (details) {
                    _tapPosition = details.globalPosition;
                  },
                  child: _selectedReaction != null
                      ? _buildSelectedReaction()
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.thumb_up_outlined, size: 20, color: AppColors.textSecondary),
                            SizedBox(width: 6),
                            Text(
                              "J'aime",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),
                _buildActionButton(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => PostCommentsSheet(postId: widget.post.id),
                    );
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded,
                          size: 20, color: AppColors.textSecondary),
                      SizedBox(width: 6),
                      Text(
                        "Commenter",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildActionButton(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const ShareBottomSheet(),
                    );
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.share_outlined, size: 20, color: AppColors.textSecondary),
                      SizedBox(width: 6),
                      Text(
                        "Partager",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    GestureTapDownCallback? onTapDown,
    required Widget child,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onTapDown: onTapDown,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedReaction() {
    final r = _reactions.firstWhere(
      (e) => e['label'] == _selectedReaction,
      orElse: () => _reactions[0],
    );
    final emoji = r['emoji'] as String;
    final color = r['color'] as Color;

    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.15).animate(
        CurvedAnimation(parent: _popController, curve: Curves.easeOut),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 6),
          Text(
            _selectedReaction!,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              _buildMenuOption(Icons.bookmark_outline_rounded, "Enregistrer", () {}),
              _buildMenuOption(Icons.link_rounded, "Copier le lien", () {}),
              _buildMenuOption(Icons.person_off_outlined, "Masquer", () {}),
              _buildMenuOption(Icons.report_outlined, "Signaler", () {}, isDestructive: true),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuOption(IconData icon, String label, VoidCallback onTap,
      {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : AppColors.textMain),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDestructive ? Colors.red : AppColors.textMain,
        ),
      ),
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(context);
        onTap();
      },
    );
  }

  void _showFullImage(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                color: Colors.black87,
                child: Center(
                  child: InteractiveViewer(
                    child: Image.network(widget.post.imageUrl!),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}