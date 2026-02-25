import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../data/models/course_model.dart';
import '../../../data/services/api_service.dart';
import '../../../core/enums/user_role.dart';
import '../../../state/auth_controller.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Admin Filter State
  String? _adminSelectedMajor; 
  final List<String> _allMajors = [
    "Tout voir", // Option to see everything
    "Génie Informatique",
    "Génie Électrique", 
    "Techniques de Management"
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final currentUser = authController.currentUser;
    final userRole = currentUser?.role ?? UserRole.student;
    final isAdmin = userRole == UserRole.admin;
    final userMajor = currentUser?.major ?? 'N/A';

    // Set default admin selection
    if (_adminSelectedMajor == null && isAdmin) {
      _adminSelectedMajor = "Tout voir";
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: const BackButton(color: AppColors.textMain),
        
        // --- DYNAMIC TITLE ---
        // If Admin: Show Dropdown. If Student: Show static text.
        title: isAdmin 
          ? _buildAdminDropdown()
          : const Text("MES COURS", style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 18)),
        
        actions: [
          // Edit button for Admins/MajorChefs
          if (userRole == UserRole.admin || userRole == UserRole.majorChef)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Mode Édition activé"))
                );
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: "Tous"), Tab(text: "En cours"), Tab(text: "Terminés")],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList('all', userRole, userMajor),
          _buildList('active', userRole, userMajor),
          _buildList('completed', userRole, userMajor),
        ],
      ),
    );
  }

  // Admin Dropdown Widget
  Widget _buildAdminDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _adminSelectedMajor,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
          isDense: true,
          style: const TextStyle(
            color: AppColors.textMain, 
            fontWeight: FontWeight.bold, 
            fontSize: 14
          ),
          items: _allMajors.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _adminSelectedMajor = newValue;
            });
          },
        ),
      ),
    );
  }

  Widget _buildList(String status, UserRole userRole, String userMajor) {
    final isAdmin = userRole == UserRole.admin;
    final majorFilter = isAdmin ? (_adminSelectedMajor ?? 'Tout voir') : userMajor;

    return StreamBuilder<List<CourseModel>>(
      stream: Provider.of<ApiService>(context, listen: false)
          .getCoursesStream(major: majorFilter, status: status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final courses = snapshot.data ?? [];

        if (courses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_off_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text("Aucun cours trouvé", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: courses.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final course = courses[index];
            return _CourseCard(course: course);
          },
        );
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  const _CourseCard({required this.course});

  @override
  Widget build(BuildContext context) {
    // ... (Keep existing _CourseCard implementation exactly as is)
    // Just copying the structure for context:
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Header Gradient
          Container(
            height: 80,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _getGradientColors(course.code),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                  child: Text(course.code, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                if (course.status == 'active')
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow_rounded, color: AppColors.primary, size: 16),
                  )
              ],
            ),
          ),
          
          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(course.professor, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Progress Bar
                if (course.status != 'upcoming') ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Progression", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text("${course.progress}%", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: course.progress / 100,
                      backgroundColor: AppColors.background,
                      color: AppColors.primary,
                      minHeight: 6,
                    ),
                  ),
                ],
                
                const SizedBox(height: 16),
                const Divider(),
                
                // Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${course.credits} Crédits • ${course.hours}", style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    TextButton(
                      onPressed: () {},
                      child: const Text("Accéder", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    )
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getGradientColors(String code) {
    if (code.contains("1")) return [Colors.purple, Colors.deepPurple];
    if (code.contains("2")) return [Colors.blue, Colors.lightBlue];
    if (code.contains("3")) return [Colors.orange, Colors.deepOrange];
    return [const Color(0xFF2563EB), const Color(0xFF1D4ED8)];
  }
}