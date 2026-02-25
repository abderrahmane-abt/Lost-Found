import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/notifications/notifications_page.dart';
import '../screens/search/global_search_page.dart';
import '../../data/services/api_service.dart';
import '../../data/models/notification_model.dart';

class HomeAppBar extends StatefulWidget implements PreferredSizeWidget {
  final VoidCallback onMenuClick;

  const HomeAppBar({super.key, required this.onMenuClick});

  @override
  State<HomeAppBar> createState() => _HomeAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _HomeAppBarState extends State<HomeAppBar> {
  final ApiService _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.35,
            height: kToolbarHeight - 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/connectnobg.png', // Ensure this asset exists
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, Colors.blueGrey], // Replace with a valid color
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text("E", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.grey),
          onPressed: () {
            // Updated Navigation
            Navigator.push(context, MaterialPageRoute(builder: (context) => const GlobalSearchPage()));
          },
        ),
        StreamBuilder<List<NotificationModel>>(
          // Protect the stream from being called when the user is not logged in.
          stream: Supabase.instance.client.auth.currentUser != null
              ? _apiService.getNotificationsStream()
              : Stream.value([]),
          builder: (context, snapshot) {
            int unreadCount = 0;
            if (snapshot.hasData) {
              unreadCount = snapshot.data!.where((n) => !n.isRead).length;
            }
            
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none, color: Colors.grey),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NotificationsPage()),
                    );
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '$unreadCount',
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
              ],
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.grey),
          onPressed: widget.onMenuClick,
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}