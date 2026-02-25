import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/network_or_asset_avatar.dart';
import '../profile/public_profile_page.dart';

class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage({super.key});

  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();
  List<ProfileModel> _searchResults = [];
  bool _isSearching = false;
  String _currentQuery = '';

  void _searchUsers(String query) {
    _currentQuery = query;
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _isSearching = true);
    _apiService.searchUsers(query.trim()).then((users) {
      if (mounted && _currentQuery == query) { // Ensure we are not updating with stale results
        setState(() {
          _searchResults = users;
          _isSearching = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: const BackButton(color: AppColors.textMain),
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            onChanged: (val) {
              _searchUsers(val);
            },
            decoration: InputDecoration(
              hintText: "Rechercher...",
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: _searchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 18, color: Colors.grey), onPressed: () { _searchController.clear(); _searchUsers(''); }) : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ),
      body: _searchController.text.trim().isNotEmpty ? _buildSearchResults() : _buildSuggestions(),
    );
  }

  Widget _buildSuggestions() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Recent Searches
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Récents", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextButton(onPressed: () {}, child: const Text("Tout voir", style: TextStyle(fontSize: 13))),
          ],
        ),
        _buildRecentItem("Examen Python", true),
        _buildRecentItem("Club Robotique", false),
        
        const Divider(height: 32),

        // Suggested People (TODO: Implement with real data from Supabase)
        const Text("Personnes que vous connaissez peut-être", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Chargement des suggestions...", style: TextStyle(color: Colors.grey)),
          ),
        ),
        
        const Divider(height: 32),

        // Suggested Groups (TODO: Implement with real data from Supabase)
        const Text("Groupes recommandés", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Chargement des groupes...", style: TextStyle(color: Colors.grey)),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[200]),
            const SizedBox(height: 16),
            Text("Aucun résultat pour '${_searchController.text}'", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Essayez un autre nom.", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final user = _searchResults[index];
        return ListTile(
          leading: NetworkOrAssetAvatar(imageUrl: user.avatarUrl, radius: 24),
          title: Text(user.fullName),
          subtitle: Text(user.major ?? 'Filière non spécifiée'),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => PublicProfilePage(userId: user.id)));
          },
        );
      },
    );
  }

  Widget _buildRecentItem(String text, bool isSearch) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
        child: Icon(isSearch ? Icons.search : Icons.group, size: 18, color: AppColors.textMain),
      ),
      title: Text(text),
      trailing: const Icon(Icons.close, size: 16, color: Colors.grey),
      onTap: () {
        setState(() {
          _searchController.text = text;
          _searchUsers(text);
        });
      },
    );
  }
}
