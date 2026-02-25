import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';
import '../models/announcement_model.dart';
import '../models/schedule_model.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../models/chat_room_model.dart';
import '../models/club_model.dart';
import '../models/community_model.dart';
import '../models/course_model.dart';
import '../models/profile_model.dart';
import '../models/role_assignment_model.dart';
import '../../date_formatter.dart';

class ApiService {
  String get _userId {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      // This will prevent crashes on initial load if user is not yet available.
      // Queries using an empty ID will fail gracefully or return empty results.
      debugPrint("Warning: ApiService._userId called with no authenticated user.");
      return '';
    }
    return user.id;
  }
  Future<List<PostModel>> fetchPosts() async {
    try {
      // Direct SQL-like query from the phone
      final response = await Supabase.instance.client
          .from('posts')
          .select('*, profiles(full_name, avatar_url, major)') // Join with profiles table
          .order('created_at', ascending: false);

      // Map the JSON data to your model
      final List<dynamic> data = response as List<dynamic>;
      return data.map((item) {
        final profile = item['profiles']; // Joined data
        return PostModel(
          id: item['id'].toString(),
          userId: item['profile_id'],
          userName: profile?['full_name'] ?? 'Utilisateur Inconnu',
          userAvatar: profile?['avatar_url'] ?? 'assets/images/neutral.png',
          userBadge: profile?['major'] ?? 'N/A',
          timeAgo: formatDate(DateTime.parse(item['created_at'])),
          content: item['content'] ?? "",
          imageUrl: item['image_url'],
          likes: item['likes'] ?? 0,
          comments: item['comments_count'] ?? 0,
          reactionCounts: null, // Let the model handle default
        );
      }).toList();

    } catch (e) {
      debugPrint("Error fetching posts: $e");
      return [];
    }
  }

  Future<List<PostModel>> fetchPostsForUser(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('posts')
          .select('*, profiles!inner(full_name, avatar_url, diploma, year)') // Use inner join to ensure profile exists
          .eq('profile_id', userId)
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data.map((item) {
        final profile = item['profiles'];
        return PostModel(
          id: item['id'].toString(),
          userId: item['profile_id'],
          userName: profile['full_name'] ?? 'Utilisateur Inconnu',
          userAvatar: profile['avatar_url'] ?? 'assets/images/profile.png',
          userBadge: "${profile['year']} ${profile['diploma']}",
          timeAgo: formatDate(DateTime.parse(item['created_at'])),
          content: item['content'] ?? "",
          imageUrl: item['image_url'],
          likes: item['likes'] ?? 0,
          comments: item['comments_count'] ?? 0,
          reactionCounts: null, // Let the model handle default
        );
      }).toList();
    } catch (e) {
      debugPrint("Error fetching posts for user $userId: $e");
      return [];
    }
  }

  Stream<List<PostModel>> getPostsStream() {
    final stream = Supabase.instance.client
        .from('posts')
        .stream(primaryKey: ['id']).order('created_at', ascending: false);

    // Use asyncMap to fetch related profile data for each batch of posts
    return stream.asyncMap((postsData) async {
      if (postsData.isEmpty) {
        return [];
      }

      // Get all unique profile IDs from the posts
      final profileIds =
          postsData.map((post) => post['profile_id']).whereType<String>().toSet().toList();

      if (profileIds.isEmpty) {
        // Fallback for posts that might not have a profile_id
        return postsData.map((item) => PostModel(
              id: item['id'].toString(),
              userId: item['profile_id'] ?? '',
              userName: 'Utilisateur Inconnu',
              userAvatar: 'assets/images/profile.png',
              userBadge: 'N/A',
              timeAgo: formatDate(DateTime.parse(item['created_at'])),
              content: item['content'] ?? "",
              imageUrl: item['image_url'],
              likes: item['likes'] ?? 0,
              comments: item['comments_count'] ?? 0,
              reactionCounts: null,
            )).toList();
      }

      // Fetch all the needed profiles in a single query
      final profilesData = await Supabase.instance.client
          .from('profiles')
          .select('id, full_name, avatar_url, major')
          .inFilter('id', profileIds);

      // Create a map for easy lookup
      final profilesMap = { for (var p in profilesData) p['id'] as String: p };

      // Map posts to PostModel, enriching with profile data
      return postsData.map((item) {
        final profile = profilesMap[item['profile_id']];
        return PostModel(
          id: item['id'].toString(),
          userId: item['profile_id'],
          userName: profile?['full_name'] ?? 'Utilisateur Inconnu',
          userAvatar: profile?['avatar_url'] ?? 'assets/images/profile.png',
          userBadge: profile?['major'] ?? 'N/A',
          timeAgo: formatDate(DateTime.parse(item['created_at'])),
          content: item['content'] ?? "",
          imageUrl: item['image_url'],
          likes: item['likes'] ?? 0,
          comments: item['comments_count'] ?? 0,
          reactionCounts: null,
        );
      }).toList();
    });
  }

  Stream<List<PostModel>> getPostsStreamForUser(String userId) {
    final stream = Supabase.instance.client
        .from('posts')
        .stream(primaryKey: ['id'])
        .eq('profile_id', userId) // Filter by user
        .order('created_at', ascending: false);

    // This stream only contains the user's posts, but not their profile info.
    // Since it's for a specific user's profile page, we can fetch their profile once
    // and combine it with each post for optimal performance.
    return stream.asyncMap((postsData) async {
      if (postsData.isEmpty) return [];

      // Fetch the user's profile just once.
      final profileData = await Supabase.instance.client
          .from('profiles')
          .select('full_name, avatar_url, major, diploma, year') // Added diploma, year for consistency
          .eq('id', userId)
          .maybeSingle(); // Changed to maybeSingle for robustness

      return postsData.map((item) {
        return PostModel(
          id: item['id'].toString(),
          userId: userId, // The user ID is known in this context
          userName: profileData?['full_name'] ?? 'Utilisateur Inconnu',
          userAvatar: profileData?['avatar_url'] ?? 'assets/images/profile.png',
          userBadge: profileData?['major'] ?? 'N/A',
          timeAgo: formatDate(DateTime.parse(item['created_at'])), // Assuming created_at is always present
          content: item['content'] ?? "",
          imageUrl: item['image_url'],
          likes: item['likes'] ?? 0,
          comments: item['comments_count'] ?? 0,
          reactionCounts: null,
        );
      }).toList();
    });
  }

  Future<String> uploadPostImage(File imageFile) async {
    try {
      final filePath = 'posts/$_userId/${DateTime.now().millisecondsSinceEpoch}.jpg';

      await Supabase.instance.client.storage
          .from('post-images')
          .upload(filePath, imageFile);

      final imageUrl = Supabase.instance.client.storage
          .from('post-images')
          .getPublicUrl(filePath);

      return imageUrl;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      rethrow;
    }
  }

  Future<void> createPost({required String content, String? imageUrl}) async {
    try {
      await Supabase.instance.client.from('posts').insert({
        'profile_id': _userId,
        'content': content,
        'image_url': imageUrl,
      });
    } catch (e) {
      debugPrint('Error creating post: $e');
      rethrow;
    }
  }

  Future<void> toggleReaction(String postId, String reactionType) async {
    // First, check if a reaction already exists
    final existing = await Supabase.instance.client
        .from('post_reactions')
        .select('id, reaction_type')
        .eq('post_id', postId)
        .eq('profile_id', _userId)
        .maybeSingle();

    if (existing == null) {
      // No reaction exists, so insert a new one
      await Supabase.instance.client.from('post_reactions').insert({
        'post_id': postId,
        'profile_id': _userId,
        'reaction_type': reactionType,
      });
    } else {
      // A reaction exists
      if (existing['reaction_type'] == reactionType) {
        // Same reaction, so delete it (toggle off)
        await Supabase.instance.client
            .from('post_reactions')
            .delete()
            .match({'id': existing['id']});
      } else {
        // Different reaction, so update it
        await Supabase.instance.client
            .from('post_reactions')
            .update({'reaction_type': reactionType}).match({'id': existing['id']});
      }
    }
  }

  Stream<List<CommentModel>> getCommentsStream(String postId) {
    return Supabase.instance.client
        .from('post_comments')
        .stream(primaryKey: ['id'])
        .eq('post_id', postId)
        .order('created_at')
        .asyncMap((commentMaps) async {
      if (commentMaps.isEmpty) return [];

      final profileIds =
          commentMaps.map((c) => c['profile_id'] as String).toSet().toList();
      final profilesData = await Supabase.instance.client
          .from('profiles')
          .select('id, full_name, avatar_url')
          .inFilter('id', profileIds);
      final profilesMap = {for (var p in profilesData) p['id']: p};

      return commentMaps.map((commentMap) {
        final profile = profilesMap[commentMap['profile_id']];
        return CommentModel(
          id: commentMap['id'].toString(),
          userName: profile?['full_name'] ?? 'Utilisateur Inconnu',
          userAvatar: profile?['avatar_url'] ?? 'assets/images/profile.png',
          content: commentMap['content'],
          timeAgo: formatDate(DateTime.parse(commentMap['created_at'])),
        );
      }).toList();
    });
  }

  Future<void> addComment(String postId, String content) async {
    await Supabase.instance.client.from('post_comments').insert(
        {'post_id': postId, 'profile_id': _userId, 'content': content});
  }

  Future<void> toggleCommentReaction(String commentId, String reactionType) async {
    try {
      final existing = await Supabase.instance.client
          .from('comment_reactions')
          .select('id')
          .eq('comment_id', commentId)
          .eq('profile_id', _userId)
          .maybeSingle();

      if (existing == null) {
        // No reaction exists, so insert a new one
        await Supabase.instance.client.from('comment_reactions').insert({
          'comment_id': commentId,
          'profile_id': _userId,
          'reaction_type': reactionType,
        });
      } else {
        // Reaction exists, so delete it (toggle off)
        await Supabase.instance.client.from('comment_reactions').delete().match({'id': existing['id']});
      }
    } catch (e) {
      debugPrint("Error toggling comment reaction: $e");
    }
  }

  // --- Profile & Settings ---
  Future<int> getPostCount(String userId) async {
    final response = await Supabase.instance.client
        .from('posts')
        .select('id')
        .eq('profile_id', userId)
        .count();
    return response.count;
  }

  Future<int> getFollowerCount(String userId) async {
    // Counts how many people are following the given userId
    final response = await Supabase.instance.client
        .from('followers')
        .select('id')
        .eq('following_id', userId)
        .count();
    return response.count;
  }

  Future<Map<String, int>> getProfileStats(String userId) async {
    try {
      // 1. Nombre de posts total
      // Utilisation de .count() avec CountOption.exact pour obtenir le chiffre réel
      final posts = await Supabase.instance.client
          .from('posts')
          .select('id')
          .eq('profile_id', userId)
          .count(CountOption.exact);

      // 2. Nombre de photos (posts avec image_url remplie)
      final photos = await Supabase.instance.client
          .from('posts')
          .select('id')
          .eq('profile_id', userId)
          .not('image_url', 'is', null)
          .count(CountOption.exact);

      // 3. Nombre d'amis (amis acceptés)
      final friends = await Supabase.instance.client
          .from('friendships')
          .select('id')
          .or('user_id_1.eq.$userId,user_id_2.eq.$userId')
          .eq('status', 'accepted')
          .count(CountOption.exact);

      return {
        'posts': posts.count,
        'photos': photos.count,
        'friends': friends.count,
      };
    } catch (e) {
      debugPrint("Erreur stats: $e");
      return {'posts': 0, 'photos': 0, 'friends': 0};
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      // Create a mutable copy to handle file uploads without affecting the original map.
      final updateData = Map<String, dynamic>.from(data);

      // Check if a new avatar file is being uploaded from the onboarding or settings page.
      if (updateData.containsKey('avatar_file') &&
          updateData['avatar_file'] is File) {
        final avatarFile = updateData['avatar_file'] as File;
        final fileExtension = avatarFile.path.split('.').last;
        final filePath =
            'avatars/$_userId/${DateTime.now().millisecondsSinceEpoch}.$fileExtension';

        // 1. Upload the new avatar to Supabase Storage (ensure 'avatars' bucket exists).
        try {
          await Supabase.instance.client.storage
              .from('avatars')
              .upload(filePath, avatarFile);
        } on StorageException catch (e) {
          // Catch storage-specific errors (like RLS violations) and rethrow a clearer exception.
          debugPrint("Avatar upload failed with StorageException: ${e.message}");
          throw Exception('L\'upload de l\'avatar a échoué. Vérifiez les permissions. (${e.statusCode})');
        }

        // 2. Get the public URL of the uploaded file.
        final imageUrl = Supabase.instance.client.storage
            .from('avatars')
            .getPublicUrl(filePath);

        // 3. Set the 'avatar_url' for the database update.
        updateData['avatar_url'] = imageUrl;

        // 4. Remove the temporary file key from the map before updating the database.
        updateData.remove('avatar_file');
      }
      // Add the user ID to ensure upsert works correctly.
      updateData['id'] = _userId;
      // 5. Proceed with updating the profile data in the database.
      // Use upsert to create the profile if it doesn't exist (e.g., during signup race conditions)
      // or update it if it does.
      await Supabase.instance.client.from('profiles').upsert(updateData);
    } catch (e) {
      debugPrint("Error updating profile: $e");
      rethrow;
    }
  }

  // --- Roles & Assignments ---
  Stream<List<RoleAssignmentModel>> getRoleAssignmentsStream() {
    final stream = Supabase.instance.client
        .from('role_assignments')
        .stream(primaryKey: ['id']).order('title');

    return stream.asyncMap((assignmentsData) async {
      if (assignmentsData.isEmpty) return [];

      final assignedUserIds = assignmentsData
          .map((a) => a['assigned_user_id'])
          .whereType<String>()
          .toSet()
          .toList();

      Map<String, dynamic> profilesMap = {};
      if (assignedUserIds.isNotEmpty) {
        final profilesData = await Supabase.instance.client
            .from('profiles')
            .select('id, full_name, avatar_url')
            .inFilter('id', assignedUserIds);
        profilesMap = {for (var p in profilesData) p['id'] as String: p};
      }

      return assignmentsData.map((assignment) {
        final profile = profilesMap[assignment['assigned_user_id']];
        return RoleAssignmentModel.fromMap(assignment, profile);
      }).toList();
    });
  }

  Future<void> assignRoleToUser(String assignmentId, String? userId) async {
    try {
      await Supabase.instance.client
          .from('role_assignments')
          .update({'assigned_user_id': userId})
          .eq('id', assignmentId);
    } catch (e) {
      debugPrint("Error assigning role: $e");
      rethrow;
    }
  }

  // --- Schedules ---
  Future<List<ScheduleModel>> getSchedules(String major, String year) async {
    try {
      final response = await Supabase.instance.client
          .from('schedules')
          .select()
          .eq('major', major)
          .eq('year', year)
          .order('day_index', ascending: true)
          .order('start_time', ascending: true);
      return response.map((item) => ScheduleModel.fromJson(item)).toList();
    } catch (e) {
      debugPrint("Error fetching schedules: $e");
      return [];
    }
  }

  // --- Messaging ---
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return Supabase.instance.client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at')
        .asyncMap((messageMaps) async {
      if (messageMaps.isEmpty) return [];

      // This is inefficient if many users are in the chat, but necessary for avatars/names.
      // A better approach would be to have profile info cached or denormalized.
      final profileIds =
          messageMaps.map((m) => m['profile_id'] as String).toSet().toList();
      final profilesData = await Supabase.instance.client
          .from('profiles')
          .select('id, full_name, avatar_url')
          .inFilter('id', profileIds);
      final profilesMap = {for (var p in profilesData) p['id']: p};

      // Assumes MessageModel has a factory `fromMapWithProfile`
      return messageMaps.map((messageMap) {
        final profile = profilesMap[messageMap['profile_id']];
        // You will need to create this factory in your MessageModel class
        return MessageModel.fromMapWithProfile(messageMap, profile);
      }).toList();
    });
  }

  Future<void> sendMessage(String chatId, String content) async {
    await Supabase.instance.client.from('messages').insert(
        {'chat_id': chatId, 'profile_id': _userId, 'content': content});
  }

  Stream<List<ChatRoomModel>> getChatRoomsStream() {
    // This is a complex query that is best handled by a database function (e.g., `get_chat_rooms_for_user`)
    // For this example, we'll simulate it with client-side logic, which is less efficient.
    // The function would return a list of rooms with the other participant's profile and last message details.

    // 1. Get all chat rooms the user is a part of.
    return Supabase.instance.client
        .from('chat_participants')
        .stream(primaryKey: ['chat_id', 'profile_id'])
        .eq('profile_id', _userId)
        .asyncMap((userParticipantRows) async {
          if (userParticipantRows.isEmpty) return [];

          final chatIds = userParticipantRows.map((row) => row['chat_id'] as String).toList();

          // For each chat, we need to fetch the other participant and the last message.
          // This is an N+1 query problem and should be optimized with a DB function in production.
          final List<ChatRoomModel> chatRooms = [];
          for (var chatId in chatIds) {
            // Get other participant
            final otherParticipantRow = await Supabase.instance.client
                .from('chat_participants')
                .select('profiles(*)') // Fetch the full profile
                .eq('chat_id', chatId)
                .neq('profile_id', _userId)
                .maybeSingle(); // Changed to maybeSingle for robustness

            if (otherParticipantRow != null && otherParticipantRow['profiles'] != null) {
              // Get last message (simplified)
              final lastMessage = await Supabase.instance.client.from('messages').select().eq('chat_id', chatId).order('created_at', ascending: false).limit(1).maybeSingle();

              chatRooms.add(ChatRoomModel(
                id: chatId,
                otherParticipant: ProfileModel.fromJson(otherParticipantRow['profiles']),
                lastMessage: lastMessage?['content'] ?? 'Aucun message', // Assuming content is always present
                lastMessageAt: lastMessage != null ? DateTime.parse(lastMessage['created_at']) : DateTime.now(),
                unreadCount: 0, // This would require another query
              ));
            }
          }
          return chatRooms;
        });
  }

  // --- Notifications ---
  Stream<List<NotificationModel>> getNotificationsStream() {
    return Supabase.instance.client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', _userId)
        .order('created_at', ascending: false)
        .map((maps) => maps.map((map) => NotificationModel.fromJson(map)).toList());
  }

  // --- Announcements ---
  Stream<List<AnnouncementModel>> getAnnouncementsStream(String userMajor) {
    // This query gets all global announcements OR announcements for the user's major
    return Supabase.instance.client
        .from('announcements')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((maps) {
          final announcements = maps.map((map) => AnnouncementModel.fromJson(map)).toList();
          // Client-side filter to replicate the 'OR' logic
          return announcements.where((ann) => (ann.targetMajors == null || ann.targetMajors!.isEmpty) || (ann.targetMajors?.contains(userMajor) ?? false)).toList();
        });
  }

  Future<void> addAnnouncement(Map<String, dynamic> data) async {
    data['profile_id'] = _userId; // Add who is creating it
    await Supabase.instance.client.from('announcements').insert(data);
  }

  Future<void> updateAnnouncement(int id, Map<String, dynamic> data) async {
    await Supabase.instance.client.from('announcements').update(data).eq('id', id);
  }

  Future<void> deleteAnnouncement(int id) async {
    await Supabase.instance.client.from('announcements').delete().eq('id', id);
  }

  // --- Social & Discovery ---

  Future<ProfileModel?> fetchProfile(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (response == null) return null;
      return ProfileModel.fromJson(response);
    } catch (e) {
      debugPrint("Error fetching profile for user $userId: $e");
      return null;
    }
  }

  Future<List<ProfileModel>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    try {
      // Calling the RPC function 'search_users' which is optimized for this task.
      // It automatically filters out the current user.
      final response = await Supabase.instance.client.rpc(
        'search_users',
        params: {'search_query': query},
      );
      // The RPC returns a list of profiles that match the query.
      return (response as List<dynamic>).map((data) => ProfileModel.fromJson(data)).toList();
    } catch (e) {
      debugPrint("Error searching users: $e");
      return [];
    }
  }

  Future<Map<String, String?>> getFriendshipStatus(String otherUserId) async {
    if (otherUserId == _userId) return {'status': 'is_self'};

    try {
      // Use the dedicated RPC function for better performance and cleaner code.
      final response = await Supabase.instance.client.rpc(
        'friendship_status',
        params: {'p_user_id': _userId, 'p_other_user_id': otherUserId},
      ).single();
      // The RPC returns a JSON object with status, request_id, and requester_id.
      return Map<String, String?>.from(response);
    } catch (e) {
      debugPrint("Error getting friendship status: $e");
      return {'status': 'none'}; // Default to 'none' on error.
    }
  }

  // --- Friendship ---
  Stream<List<ProfileModel>> getFriendsStream() {
    // Get accepted friendships where current user is either user_id_1 or user_id_2
    // Client-side filtering is used because Supabase streams don't support 'or' filters.
    return Supabase.instance.client
        .from('friendships')
        .stream(primaryKey: ['id']) // Stream all friendship changes
        .asyncMap((friendshipRows) async {
      final acceptedFriendships = friendshipRows.where((row) {
        final isParticipant = row['user_id_1'] == _userId || row['user_id_2'] == _userId;
        return isParticipant && row['status'] == 'accepted';
      }).toList();

      if (acceptedFriendships.isEmpty) return [];

      final friendIds = acceptedFriendships.map((row) {
        return row['user_id_1'] == _userId
            ? row['user_id_2']
            : row['user_id_1'];
      }).toSet().toList();

      if (friendIds.isEmpty) return [];
      final profilesData = await Supabase.instance.client
          .from('profiles')
          .select()
          .inFilter('id', friendIds); // The 'in_' method is correct.
      return profilesData.map((map) => ProfileModel.fromJson(map)).toList();
    });
  }

  Stream<List<ProfileModel>> getFriendRequestsStream() {
    // Get pending requests where current user is the receiver (user_id_2)
    return Supabase.instance.client
        .from('friendships')
        .stream(primaryKey: ['id'])
        .eq('user_id_2', _userId) // Stream requests where the user is the receiver
        .asyncMap((friendshipRows) async {
      // Client-side filter for 'pending' status, as chaining multiple 'eq' on streams is not supported.
      final pendingRequests =
          friendshipRows.where((row) => row['status'] == 'pending').toList();
      
      if (pendingRequests.isEmpty) return [];

      // Get the profile of the requesters (user_id_1)
      final requesterIds = pendingRequests.map((row) => row['user_id_1'] as String).toSet().toList();
      if (requesterIds.isEmpty) return [];
      final profilesData = await Supabase.instance.client
          .from('profiles')
          .select()
          .inFilter('id', requesterIds); // The 'in_' method is correct.
      return profilesData.map((map) => ProfileModel.fromJson(map)).toList();
    });
  }

  Future<void> sendFriendRequest(String toUserId) async {
    try {
      // Avoid creating duplicate requests
      // Check if a friendship (pending or accepted) already exists between the two users
      final existing = await Supabase.instance.client
          .from('friendships')
          .select('id')
          .or('and(user_id_1.eq.$_userId,user_id_2.eq.$toUserId),and(user_id_1.eq.$toUserId,user_id_2.eq.$_userId)')
          .maybeSingle();

      if (existing == null) {
        await Supabase.instance.client.from('friendships').insert({
          'user_id_1': _userId, // requester
          'user_id_2': toUserId, // receiver
          'status': 'pending',
        });
      }
    } catch (e) {
      debugPrint("Error sending friend request: $e");
      rethrow;
    }
  }

  Future<void> acceptFriendRequest(String requesterId) async {
    try {
      // Find the specific friendship request row
      final request = await Supabase.instance.client
          .from('friendships')
          .select('id')
          .eq('user_id_1', requesterId) // The one who sent the request
          .eq('user_id_2', _userId)     // The one who is accepting
          .eq('status', 'pending')
          .maybeSingle();

      if (request != null) {
        // Update the status to 'accepted'
        await Supabase.instance.client
            .from('friendships')
            .update({'status': 'accepted'})
            .eq('id', request['id']);
      }
    } catch (e) {
      debugPrint("Error accepting friend request: $e");
      rethrow;
    }
  }

  Future<void> unfriend(String friendshipId) async {
    try {
      await Supabase.instance.client
          .from('friendships')
          .delete()
          .eq('id', friendshipId);
    } catch (e) {
      debugPrint("Error unfriending: $e");
      rethrow;
    }
  }
  // --- Clubs & Groups ---
  Stream<List<ClubModel>> getClubsStream(String category) {
    final streamBuilder = Supabase.instance.client
        .from('clubs')
        .stream(primaryKey: ['id']);

    final orderedStream = (category == 'All')
        ? streamBuilder.order('name')
        : streamBuilder.eq('category', category).order('name');

    return orderedStream
        .map((maps) => maps.map((map) => ClubModel.fromJson(map)).toList());
  }

  Stream<List<CommunityModel>> getCommunitiesStream() {
    return Supabase.instance.client
        .from('communities')
        .stream(primaryKey: ['id'])
        .order('name')
        .map((maps) =>
            maps.map((map) => CommunityModel.fromJson(map)).toList());
  }

  // --- Academic Content ---
  Stream<List<CourseModel>> getCoursesStream(
      {required String major, required String status}) {
    // Stream all courses and filter on the client due to complex filter requirements (contains/and)
    // which are not fully supported on SupabaseStreamBuilder.
    return Supabase.instance.client
        .from('courses')
        .stream(primaryKey: ['id'])
        .order('title')
        .map((maps) {
      final courses = maps.map((map) => CourseModel.fromJson(map)).toList();
      return courses.where((course) {
        final majorMatch = (major == 'Tout voir') || (course.targetMajors.contains(major));
        final statusMatch = (status == 'all') || (course.status == status);
        return majorMatch && statusMatch;
      }).toList();
    });
  }
}