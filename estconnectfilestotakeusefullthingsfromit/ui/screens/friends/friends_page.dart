import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/colors.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/network_or_asset_avatar.dart';
import 'widgets/requests_list_tab.dart';
import 'widgets/search_list_tab.dart';
import '../profile/public_profile_page.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'AMIS',
          style: TextStyle(
            color: AppColors.textMain,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            tabs: const [
              Tab(text: 'Vos Amis'),
              Tab(text: 'Demandes'),
              Tab(text: 'Rechercher'),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFriendsListTab(),
          const RequestsListTab(),
          const SearchListTab(),
        ],
      ),
    );
  }

  Widget _buildFriendsListTab() {
    // This logic should ideally be in its own file (e.g., friends_list_tab.dart)
    // but is placed here to fulfill the request based on the provided context.
    final apiService = context.read<ApiService>();

    return StreamBuilder<List<ProfileModel>>(
      stream: apiService.getFriendsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }
        final friends = snapshot.data ?? [];
        if (friends.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                "Vous n'avez pas encore d'amis.\nUtilisez l'onglet 'Rechercher' pour trouver des camarades.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: friends.length,
          itemBuilder: (context, index) {
            final friend = friends[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.05),
              child: ListTile(
                leading: NetworkOrAssetAvatar(imageUrl: friend.avatarUrl, radius: 25),
                title: Text(friend.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(friend.major ?? 'Filière non spécifiée'),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PublicProfilePage(userId: friend.id)),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
