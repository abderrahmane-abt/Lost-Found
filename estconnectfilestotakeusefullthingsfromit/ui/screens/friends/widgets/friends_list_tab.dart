import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';

import '../../../../data/models/friend_model.dart';
import 'friend_card.dart';

class FriendsListTab extends StatefulWidget {
  const FriendsListTab({super.key});

  @override
  State<FriendsListTab> createState() => _FriendsListTabState();
}

class _FriendsListTabState extends State<FriendsListTab> {
  String _searchQuery = '';
  List<FriendModel> _filteredFriends = [];

  @override
  void initState() {
    super.initState();
    // TODO: Fetch friends from Supabase using apiService.getFriendsStream()
    _filteredFriends = [];
  }

  void _filterFriends(String query) {
    setState(() {
      _searchQuery = query;
      _filteredFriends = _filteredFriends
          .where((friend) => friend.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: _filterFriends,
            decoration: InputDecoration(
              hintText: 'Rechercher un ami...',
              prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filteredFriends.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, index) {
              final friend = _filteredFriends[index];
              return FriendCard(friend: friend);
            },
          ),
        ),
      ],
    );
  }
}
