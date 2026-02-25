import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../data/models/settings_model.dart';

class StudentCard extends StatelessWidget {
  final UserSettingsModel user;

  const StudentCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 240, // <--- FIX 1: Defined fixed height prevents infinite expansion
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand, // <--- FIX 2: Forces children to fill the 240px height
          children: [
            // Watermark
            Positioned(
              right: -50,
              bottom: -50,
              child: Opacity(
                opacity: 0.05,
                child: Image.asset(
                  'assets/images/est.png',
                  width: 300,
                  // Add error builder to prevent crash if asset is missing
                  errorBuilder: (c, o, s) => const SizedBox(), 
                ),
              ),
            ),
            
            Column(
              children: [
                // Header Strip
                Container(
                  height: 10,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Top Section (Logos & Title)
                      Row(
                        children: [
                          // Safe asset loading
                          Image.asset(
                            'assets/images/est.png', 
                            height: 40,
                            errorBuilder: (c, o, s) => const Icon(Icons.school, size: 40, color: Color(0xFF1E3A8A)),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "UNIVERSITÉ CHOUAÏB DOUKKALI",
                                  style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  "ÉCOLE SUPÉRIEURE DE TECHNOLOGIE",
                                  style: TextStyle(fontSize: 11, color: Color(0xFF1E3A8A), fontWeight: FontWeight.w900),
                                ),
                                Text(
                                  "SIDI BENNOUR",
                                  style: TextStyle(fontSize: 11, color: Color(0xFF1E3A8A), fontWeight: FontWeight.w900),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),

                      // Body Section
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Photo Column
                          Column(
                            children: [
                              Container(
                                width: 70,
                                height: 90,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade300),
                                  color: Colors.grey.shade100,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.zero,
                                  child: Image.asset(
                                    user.avatarUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.grey),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                color: AppColors.background,
                                child: Text(
                                  "N° ${user.apogee}",
                                  style: const TextStyle(fontSize: 9, fontFamily: 'monospace'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          
                          // Info Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildCardField("Nom & Prénom", user.fullName.toUpperCase(), isLarge: true),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(child: _buildCardField("Né(e) le", user.birthDate)),
                                    Expanded(child: _buildCardField("Diplôme", user.diploma)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                _buildCardField("Filière", user.major),
                                const SizedBox(height: 6),
                                _buildCardField("Année", user.year),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const Spacer(), // This now works because height is fixed at 240
                
                // Footer Strip
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  color: const Color(0xFF1E3A8A),
                  child: const Text(
                    "ANNÉE UNIVERSITAIRE 2025 / 2026",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardField(String label, String value, {bool isLarge = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(fontSize: 7, color: Colors.grey, fontWeight: FontWeight.bold),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isLarge ? 13 : 11,
            fontWeight: FontWeight.bold,
            color: isLarge ? const Color(0xFF1E40AF) : AppColors.textMain,
          ),
        ),
      ],
    );
  }
}