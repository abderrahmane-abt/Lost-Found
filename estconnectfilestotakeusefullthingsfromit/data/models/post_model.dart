class PostModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String userBadge;
  final String timeAgo;
  final String content;
  final String? imageUrl;
  
  // Mutable state for interactions
  int likes; // Represents total reaction count
  final int comments;
  
  // Reaction specific state
  String? reaction; // Current user's selected reaction (null if none)
  late Map<String, int> reactionCounts; // Map of 'Like': 10, 'Love': 5, etc.

  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.userBadge,
    required this.timeAgo,
    required this.content,
    this.imageUrl,
    required this.likes,
    required this.comments,
    this.reaction,
    Map<String, int>? reactionCounts,
  }) {
    // Initialize reaction counts
    // 1. If provided, create a mutable copy.
    // 2. If not provided (null/empty) but we have a total 'likes' count, 
    //    attribute all of them to 'Like' for backwards compatibility.
    if (reactionCounts != null && reactionCounts.isNotEmpty) {
      this.reactionCounts = Map<String, int>.from(reactionCounts);
    } else {
      this.reactionCounts = {
        'Like': likes
      };
    }

    // Sync the total 'likes' count to match the sum of specific reactions
    likes = this.reactionCounts.values.fold(0, (sum, count) => sum + count);
  }

  /// Handles the logic when a user clicks a reaction.
  /// [newReaction]: The type of reaction clicked (e.g., 'Like', 'Love').
  /// If the user clicks the *same* reaction they already have, it toggles off (removes reaction).
  void handleReaction(String newReaction) {
    if (reaction == newReaction) {
      // Toggle off (remove reaction)
      _decrementCount(newReaction);
      reaction = null;
    } else {
      // If switching from another reaction (e.g., Like -> Love), decrement the old one first
      if (reaction != null) {
        _decrementCount(reaction!);
      }
      // Apply new reaction
      _incrementCount(newReaction);
      reaction = newReaction;
    }
    
    // Update total count
    likes = reactionCounts.values.fold(0, (sum, count) => sum + count);
  }

  void _incrementCount(String type) {
    reactionCounts[type] = (reactionCounts[type] ?? 0) + 1;
  }

  void _decrementCount(String type) {
    if (reactionCounts.containsKey(type)) {
      int current = reactionCounts[type]!;
      if (current > 0) {
        reactionCounts[type] = current - 1;
      }
      // Optional: Remove key if 0 to keep map clean
      if (reactionCounts[type] == 0) {
        reactionCounts.remove(type);
      }
    }
  }
}