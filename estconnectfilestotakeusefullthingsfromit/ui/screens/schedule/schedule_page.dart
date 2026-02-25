import 'package:estsb_connect/data/services/api_service.dart';
import 'package:estsb_connect/state/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/enums/user_role.dart';
import '../../../data/models/schedule_model.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> with TickerProviderStateMixin {
  late DateTime _selectedDate;
  late AnimationController _fadeController;
  String? _adminSelectedMajor;
  final ApiService _apiService = ApiService();
  
  final List<String> _allMajors = [
    "Cyber Sécurité et Technologie Cloud (CSTC)",
    "l'Ingénierie des Systèmes Informatiques (ISTIW)",
    "Biotechnologies & Digitalisation (BDAPA)",
    "Génie informatique [GI]",
    "Génie equin [GE]",
    "Génie agroenvironnement [GA]",
    "Techniques de management [TM]"
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  // Helper pour obtenir le nom du jour en français
  String _getDayName(int weekday) {
    const days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthController>(context);
    final user = authProvider.currentUser;
    
    // Déterminer quelle filière afficher (celle de l'utilisateur ou celle choisie par l'admin)
    final displayMajor = (user?.role == UserRole.admin && _adminSelectedMajor != null)
        ? _adminSelectedMajor!
        : (user?.major ?? _allMajors[3]);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Emploi du Temps", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (user?.role == UserRole.admin)
            IconButton(
              icon: const Icon(Icons.filter_list, color: AppColors.primary),
              onPressed: _showAdminFilter,
            ),
        ],
      ),
      body: Column(
        children: [
          _buildCalendarHeader(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeController,
              child: FutureBuilder<List<ScheduleModel>>(
                // Appel à l'API avec la filière et l'année de l'utilisateur
                future: _apiService.getSchedules(
                  displayMajor, 
                  user?.year ?? "1A"
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Erreur de chargement : ${snapshot.error}"));
                  }

                  final allSchedules = snapshot.data ?? [];
                  // Filtrer pour le jour sélectionné (index 1-7 correspondant à lundi-dimanche)
                  final dailySchedules = allSchedules.where((s) => s.dayIndex == (_selectedDate.weekday - 1)).toList();

                  if (dailySchedules.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: dailySchedules.length,
                    itemBuilder: (context, index) => _buildScheduleCard(dailySchedules[index]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(7, (index) {
            final date = DateTime.now().add(Duration(days: index - DateTime.now().weekday + 1));
            final isSelected = date.day == _selectedDate.day && date.month == _selectedDate.month;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDate = date;
                  _fadeController.reset();
                  _fadeController.forward();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 60,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _getDayName(date.weekday).substring(0, 3),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date.day.toString(),
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textMain,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildScheduleCard(ScheduleModel schedule) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(schedule.startTime, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                const Icon(Icons.arrow_downward, size: 12, color: AppColors.primary),
                Text(schedule.endTime, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schedule.subject,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(schedule.professor ?? "TBD", style: const TextStyle(color: Colors.grey)),
                    const SizedBox(width: 12),
                    const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(schedule.room ?? "TBD", style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "Aucun cours prévu pour ce jour",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showAdminFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Filtrer par Filière", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ..._allMajors.map((major) => ListTile(
              title: Text(major),
              onTap: () {
                setState(() => _adminSelectedMajor = major);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }
}