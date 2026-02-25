import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../data/models/club_model.dart';


class ClubDetailsPage extends StatefulWidget {
  final ClubModel club;

  const ClubDetailsPage({super.key, required this.club});

  @override
  State<ClubDetailsPage> createState() => _ClubDetailsPageState();
}

class _ClubDetailsPageState extends State<ClubDetailsPage> {
  late Map<String, dynamic> _details;
  bool _showTitle = false;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    // TODO: Fetch club details from Supabase
    _details = {};
    _scrollController = ScrollController()..addListener(() {
      setState(() {
        _showTitle = _scrollController.offset > 180;
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(widget.club.color);
    final posts = _details['posts'] as List<ClubPostModel>;
    final members = _details['members'] as List<ClubMemberModel>;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // 1. Header
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: _buildCircleButton(Icons.arrow_back, () => Navigator.pop(context)),
            actions: [
              _buildCircleButton(Icons.more_vert, () {}),
              const SizedBox(width: 8),
            ],
            title: AnimatedOpacity(
              opacity: _showTitle ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Text(widget.club.name, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(widget.club.coverImage, fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20, right: 20, bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.club.name,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "${widget.club.category} • ${widget.club.members} membres",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Join Button Row
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.club.isJoined ? Colors.white : AppColors.primary,
                        foregroundColor: widget.club.isJoined ? AppColors.textMain : Colors.white,
                        side: widget.club.isJoined ? const BorderSide(color: Colors.grey) : BorderSide.none,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(widget.club.isJoined ? "Membre" : "Rejoindre", style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
                  ),
                ],
              ),
            ),
          ),

          // 3. About Section
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("À propos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(_details['about'], style: const TextStyle(height: 1.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  _buildInfoRow(Icons.location_on, _details['location']),
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.person, "Président: ${_details['president']}"),
                ],
              ),
            ),
          ),

          // 4. Feed Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text("Publications", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[700])),
            ),
          ),

          // 5. Posts List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildPostCard(posts[index]),
              childCount: posts.length,
            ),
          ),
          
          const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
        ],
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
      child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: Icon(icon, color: Colors.white, size: 20)),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildPostCard(ClubPostModel post) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(post.authorAvatar), radius: 20),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(post.date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(post.content, style: const TextStyle(fontSize: 14)),
          if (post.imageUrl != null) ...[
            const SizedBox(height: 12),
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(post.imageUrl!, fit: BoxFit.cover)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.favorite_border, size: 20, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text("${post.likes}", style: TextStyle(color: Colors.grey[600])),
              const SizedBox(width: 20),
              Icon(Icons.chat_bubble_outline, size: 20, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text("${post.comments}", style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }

  Color _getColor(String colorName) {
    switch (colorName) {
      case 'purple': return Colors.purple;
      case 'green': return Colors.green;
      case 'orange': return Colors.orange;
      case 'teal': return Colors.teal;
      case 'red': return Colors.red;
      default: return Colors.blue;
    }
  }
}