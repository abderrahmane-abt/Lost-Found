import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/services/api_service.dart';
import '../../../state/auth_controller.dart';
import '../../widgets/network_or_asset_avatar.dart';
import '../../../data/models/post_model.dart';
// import '../../widgets/post_card.dart'; // Assuming PostCard widget exists

// Placeholder for PostCard if it doesn't exist
class PostCard extends StatelessWidget {
  final PostModel post;
  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(post.content),
          ],
        ),
      ),
    );
  }
}

class PublicProfilePage extends StatefulWidget {
  final String userId;
  const PublicProfilePage({super.key, required this.userId});

  @override
  State<PublicProfilePage> createState() => _PublicProfilePageState();
}

class _PublicProfilePageState extends State<PublicProfilePage> {
  final ApiService _apiService = ApiService();
  late Future<ProfileModel?> _profileFuture;
  late Future<Map<String, String?>> _friendshipStatusFuture;
  late Future<Map<String, int>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  void _loadProfileData() {
    setState(() {
      _profileFuture = _apiService.fetchProfile(widget.userId);
      _friendshipStatusFuture = _apiService.getFriendshipStatus(widget.userId);
      _statsFuture = _apiService.getProfileStats(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([_profileFuture, _friendshipStatusFuture, _statsFuture]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data![0] == null) {
            return Scaffold(
              appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
              body: const Center(child: Text("Impossible de charger le profil.")),
            );
          }

          final profile = snapshot.data![0] as ProfileModel;
          final friendship = snapshot.data![1] as Map<String, String?>;
          final stats = snapshot.data![2] as Map<String, int>;

          return DefaultTabController(
            length: 2, // Posts and About
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    expandedHeight: 250.0,
                    floating: false,
                    pinned: true,
                    backgroundColor: Colors.white,
                    leading: const BackButton(color: AppColors.textMain),
                    flexibleSpace: FlexibleSpaceBar(
                      background: _buildProfileHeader(profile, stats),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _buildActionButtons(profile, friendship),
                  ),
                  SliverPersistentHeader(
                    delegate: _SliverTabBarDelegate(
                      const TabBar(
                        labelColor: AppColors.primary,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: AppColors.primary,
                        tabs: [
                          Tab(text: 'Publications'),
                          Tab(text: 'À propos'),
                        ],
                      ),
                    ),
                    pinned: true,
                  ),
                ];
              },
              body: TabBarView(
                children: [
                  _buildPostsTab(profile.id, friendship), // Pass friendship status
                  _buildAboutTab(profile), // This tab is always visible
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(ProfileModel profile, Map<String, int> stats) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, Color(0xFF1E40AF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          left: 16,
          right: 16,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              NetworkOrAssetAvatar(imageUrl: profile.avatarUrl, radius: 45),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      profile.fullName,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 2, color: Colors.black26)]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.major ?? 'Filière non spécifiée',
                      style: const TextStyle(color: Colors.white70, fontSize: 14, shadows: [Shadow(blurRadius: 2, color: Colors.black26)]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 100,
          right: 16,
          child: Row(
            children: [
              _buildStatColumn('Posts', stats['posts'] ?? 0),
              const SizedBox(width: 20),
              _buildStatColumn('Amis', stats['friends'] ?? 0),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildStatColumn(String label, int count) {
    return Column(
      children: [
        Text(count.toString(), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildActionButtons(ProfileModel profile, Map<String, String?> friendship) {
    final status = friendship['status'];
    final requestId = friendship['request_id'];
    final requesterId = friendship['requester_id'];

    Widget button;

    switch (status) {
      case 'none':
        button = _buildButton(label: 'Ajouter en ami', icon: Icons.person_add, onPressed: () async { await _apiService.sendFriendRequest(profile.id); _loadProfileData(); }, isPrimary: true);
        break;
      case 'pending_sent':
        button = _buildButton(label: 'Demande envoyée', icon: Icons.hourglass_top, onPressed: null);
        break;
      case 'pending_received':
        button = _buildButton(label: 'Accepter la demande', icon: Icons.check, onPressed: () async { if (requesterId != null) { await _apiService.acceptFriendRequest(requesterId); _loadProfileData(); } }, isPrimary: true);
        break;
      case 'accepted':
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              Expanded(child: _buildButton(label: 'Message', icon: Icons.message, onPressed: () {/* TODO: Navigate to chat */}, isPrimary: true)),
              const SizedBox(width: 8),
              Expanded(child: _buildButton(label: 'Ne plus être amis', icon: Icons.person_remove, onPressed: () async { if (requestId != null) { await _apiService.unfriend(requestId); _loadProfileData(); } })),
            ],
          ),
        );
      default:
        button = const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: button,
    );
  }

  Widget _buildButton({required String label, required IconData icon, required VoidCallback? onPressed, bool isPrimary = false}) {
    return SizedBox(
      height: 40,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.primary : Colors.grey.shade200,
          foregroundColor: isPrimary ? Colors.white : AppColors.textMain,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: isPrimary ? 2 : 0,
        ),
      ),
    );
  }

  Widget _buildPostsTab(String userId, Map<String, String?> friendship) {
    // Only show posts if the users are friends.
    if (friendship['status'] == 'accepted') {
      return StreamBuilder<List<PostModel>>(
        stream: _apiService.getPostsStreamForUser(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Erreur de chargement des posts."));
          }
          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return const Center(child: Text("Cet utilisateur n'a aucune publication."));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: posts.length,
            itemBuilder: (context, index) => PostCard(post: posts[index]),
          );
        },
      );
    } else {
      // Show a placeholder if they are not friends.
      return const Center(
        child: Text("Devenez amis pour voir ses publications.", style: TextStyle(color: Colors.grey)),
      );
    }
  }

  Widget _buildAboutTab(ProfileModel profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(profile.bio ?? 'Aucune biographie fournie.', style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
          const Divider(height: 32),
          const Text('Informations Académiques', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.school, 'Filière', profile.major ?? 'N/A'),
          _buildInfoRow(Icons.calendar_today, 'Année', profile.year ?? 'N/A'),
          _buildInfoRow(Icons.workspace_premium, 'Diplôme', profile.diploma ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 16),
          Text('$label: ', style: const TextStyle(color: Colors.grey)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverTabBarDelegate(this._tabBar);
  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => false;
}