import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/colors.dart';
import '../../../data/models/post_model.dart';
import '../../../core/enums/user_role.dart';
import '../../../data/services/api_service.dart';
import '../../../state/auth_controller.dart';
import '../settings/settings_page.dart';
import '../../../date_formatter.dart';
import '../../widgets/network_or_asset_avatar.dart';
import '../../widgets/post_card.dart'; // Import the PostCard widget

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Stream<List<PostModel>> _postsStream;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // It's safe to assume currentUser is not null here because the parent
    // widget builder checks for it. However, for robustness, we check.
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId != null) {
      _postsStream = _apiService.getPostsStreamForUser(userId);
    } else {
      // If no user is logged in, return an empty list of posts.
      _postsStream = Stream.value([]);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use a Consumer to listen for changes in the AuthController
    return Consumer<AuthController>(
      builder: (context, authController, child) {
        final supabaseUser = Supabase.instance.client.auth.currentUser;
        final user = authController.currentUser;

        // If the user is not logged in, show a placeholder or a login prompt.
        if (user == null) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: Text("Veuillez vous connecter pour voir votre profil.")),
          );
        }
        
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "PROFIL",
          style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER SECTION ---
            SizedBox(
              height: 280,
              child: Stack(
                children: [
                  Container(
                    height: 140,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 90,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            child: NetworkOrAssetAvatar(
                              radius: 45,
                              imageUrl: user.avatarUrl,
                            ),
                          ),
                          const Spacer(),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
                            },
                            icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                            label: const Text("Modifier", style: TextStyle(color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- INFO SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name & Verified Icon
                  Row(
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textMain),
                      ),
                      const SizedBox(width: 8),
                      if (user.role == UserRole.admin)
                         const Icon(Icons.verified, color: Color(0xFFF59E0B), size: 24) // Gold check
                      else if (user.role == UserRole.majorChef)
                         const Icon(Icons.verified, color: AppColors.primary, size: 24), // Blue check
                    ],
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Major Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "${user.year} ${user.major}",
                      style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),

                  // --- SPECIAL ROLE BADGE ---
                  if (user.role != UserRole.student) ...[
                    const SizedBox(height: 12),
                    _buildRoleBadge(user.role),
                  ],

                  const SizedBox(height: 16),
                  Text(
                    user.bio,
                    style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  
                  if (supabaseUser != null)
                    _buildDetailRow(
                      Icons.calendar_month, 
                      "Inscrit ${formatDate(DateTime.parse(supabaseUser.createdAt))}"
                    ),
                  _buildDetailRow(Icons.mail, user.email),
                  _buildDetailRow(Icons.school, "Diplôme: ${user.diploma}"),
                  _buildDetailRow(Icons.category, "Filière: ${user.major}"),
                  _buildDetailRow(Icons.badge, "N°: ${user.apogee}"),
                  
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  
                  FutureBuilder<Map<String, int>>(
                    future: _apiService.getProfileStats(user.id),
                    builder: (context, snapshot) {
                      // Valeurs par défaut pendant le chargement
                      final stats = snapshot.data ?? {'posts': 0, 'photos': 0, 'friends': 0};
                      
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround, 
                        children: [
                          _buildStatItem("Amis", stats['friends'].toString(), Icons.group),
                          _buildStatItem("Posts", stats['posts'].toString(), Icons.message),
                          _buildStatItem("Photos", stats['photos'].toString(), Icons.image)
                        ]
                      );
                    }
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // --- POSTS LIST (UPDATED) ---
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(horizontal: 0), // Removed padding to match feed style
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text("Mes Publications", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                  StreamBuilder<List<PostModel>>(
                    stream: _postsStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text("Erreur: ${snapshot.error}"));
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: Text("Aucune publication pour le moment."),
                          ),
                        );
                      }
                      final posts = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: posts.length,
                        itemBuilder: (context, index) => PostCard(post: posts[index]),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
      },
    );
  }


  // --- HIGH LEVEL ROLE BADGE ---
  Widget _buildRoleBadge(UserRole role) {
    final isAdmin = role == UserRole.admin;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: isAdmin 
          ? const LinearGradient( // Admin: Gold Premium Gradient
              colors: [Color(0xFFD97706), Color(0xFFF59E0B)], 
              begin: Alignment.topLeft, 
              end: Alignment.bottomRight
            )
          : const LinearGradient( // Chef: Professional Indigo Gradient
              colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
              begin: Alignment.topLeft, 
              end: Alignment.bottomRight
            ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (isAdmin ? const Color(0xFFF59E0B) : const Color(0xFF2563EB)).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.security_rounded : Icons.school_rounded,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            isAdmin ? "ADMINISTRATEUR" : "RESPONSABLE DE FILIÈRE",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}