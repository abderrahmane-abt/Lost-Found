import 'package:flutter/material.dart';
import '../../components/app_bar.dart';
import '../../components/bottom_nav.dart';
import '../../components/drawer.dart';
import '../../../data/services/api_service.dart'; // Import ApiService
import '../../../data/models/post_model.dart';   // Import PostModel
import '../friends/friends_page.dart';
import '../chats/chats_page.dart';
import '../profile/profile_page.dart';
import '../../../core/constants/colors.dart';
import '../../widgets/announcement_ticker.dart';
import '../../widgets/create_post_widget.dart';
import '../../widgets/post_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0; // 0 = Home
  final ApiService _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      endDrawer: const HomeDrawer(),
      appBar: _currentIndex == 0
          ? HomeAppBar(
              onMenuClick: () {
                _scaffoldKey.currentState?.openEndDrawer();
              },
            )
          : null,
      body: _buildBody(),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AnnouncementTicker(),
              const SizedBox(height: 16),
              const CreatePostWidget(),
              StreamBuilder<List<PostModel>>(
                stream: _apiService.getPostsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                        child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    ));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Erreur: ${snapshot.error}"));
                  }
                  final posts = snapshot.data ?? [];
                  if (posts.isEmpty) {
                    return const Center(
                        child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text("Aucune publication pour le moment."),
                    ));
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: posts.length,
                    itemBuilder: (context, index) => PostCard(post: posts[index]),
                  );
                },
              ),
              const SizedBox(height: 80),
            ],
          ),
        );
      case 1:
        return const FriendsPage();
      case 2:
        return const ChatsPage();
      case 3:
        return const ProfilePage();
      default:
        return const Center(child: Text("Error"));
    }
  }
}
