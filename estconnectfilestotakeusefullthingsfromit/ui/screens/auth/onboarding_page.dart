import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../state/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import '../../widgets/glass_input.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late PageController _pageController;
  late PageController _featurePageController;
  int _currentPage = 0;
  int _featurePage = 0;
  File? _avatarImage;
  String? _selectedGender;
  final _bioController = TextEditingController();
  bool _isLoading = false;
  bool _isNavigatingToNextStep = false;

  final List<String> _genders = ['Masculin', 'Féminin', 'Autre'];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _featurePageController = PageController();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
    _featurePageController.addListener(() {
      setState(() {
        _featurePage = _featurePageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _featurePageController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _avatarImage = File(pickedFile.path);
      });
    }
  }

  String _getDefaultAvatarPath() {
    if (_selectedGender == 'Masculin') {
      return 'assets/images/male.png';
    } else if (_selectedGender == 'Féminin') {
      return 'assets/images/female.png';
    } else {
      return 'assets/images/neutral.png';
    }
  }

  Future<void> _completeOnboarding() async {
    // Session Validation: Ensure user is still logged in before proceeding.
    if (Supabase.instance.client.auth.currentUser == null) {
      if (mounted) {
        // If session is lost, redirect to login and prevent going back.
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session expirée. Veuillez vous reconnecter.')),
        );
      }
      return;
    }
    final authController = Provider.of<AuthController>(context, listen: false);
    
    setState(() => _isLoading = true);

    try {
      // Update profile with onboarding data
      final currentUser = authController.currentUser;
      final major = currentUser?.major ?? 'N/A';
      final year = currentUser?.year ?? '';
      final defaultBio = year.isNotEmpty 
          ? 'Étudiant en $major, $year'
          : 'Étudiant en $major';
      
      final updateData = <String, dynamic>{
        'gender': _selectedGender ?? 'Autre',
        'bio': _bioController.text.isNotEmpty
            ? _bioController.text
            : defaultBio,
        'is_first_time': false, // Onboarding complete
      };

      // If a custom avatar was selected, add the file to the map for the ApiService to upload.
      if (_avatarImage != null) {
        updateData['avatar_file'] = _avatarImage!;
      } else {
        // Otherwise, set the default avatar path directly.
        updateData['avatar_url'] = _getDefaultAvatarPath();
      }
      // Call updateProfile once with the prepared data.
      await authController.updateProfile(updateData);

      // Navigate to HomePage
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/home',
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress Indicator
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    2,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _currentPage >= index ? 24 : 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: _currentPage >= index
                            ? Colors.blue[400]
                            : Colors.white.withOpacity(0.2),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _currentPage >= index
                              ? Colors.blue[400]
                              : Colors.white.withOpacity(0.2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // PageView
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(), // Prevent swipe
                  children: [
                    _buildProfileCustomizationStep(),
                    _buildFeatureTutorialStep(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCustomizationStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'Personnalisez votre profil',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Complétez votre profil pour que vos camarades puissent vous reconnaître',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.7)),
          ),
          const SizedBox(height: 40),

          // Avatar Picker
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.blue[400]!,
                    Colors.blue[600]!,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: _avatarImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.file(
                          _avatarImage!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ajouter photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Appuyez pour changer',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 40),

          // Gender Selection
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Genre',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _genders.map((gender) {
                  final isSelected = _selectedGender == gender;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedGender = gender),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? Colors.blue[400]
                            : Colors.white.withOpacity(0.08),
                        border: Border.all(
                          color: isSelected
                              ? Colors.blue[300]!
                              : Colors.white.withOpacity(0.15),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        gender,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Bio Input
          GlassInput(
            label: 'Biographie',
            hint: 'Étudiant en GI, 2ème année...',
            controller: _bioController,
            keyboardType: TextInputType.multiline,
          ),
          const SizedBox(height: 60),

          // Next Button
          _buildButton(
            label: _isNavigatingToNextStep ? 'Chargement...' : 'Suivant',
            onPressed: _isNavigatingToNextStep ? null : () {
              if (_selectedGender == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Veuillez sélectionner un genre')),
                );
                return;
              }
              setState(() => _isNavigatingToNextStep = true);
              _pageController.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
              // Reset the flag after the animation is likely complete to allow navigating back.
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  setState(() => _isNavigatingToNextStep = false);
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureTutorialStep() {
    final features = [
      {
        'icon': Icons.chat_bubble_outline,
        'title': 'Chat en temps réel',
        'description': 'Communiquez instantanément avec vos camarades de classe',
        'color': Colors.blue,
      },
      {
        'icon': Icons.calendar_today,
        'title': 'Emplois du temps',
        'description': 'Consultez vos cours et les schedules du campus',
        'color': Colors.purple,
      },
      {
        'icon': Icons.group,
        'title': 'Clubs et groupes',
        'description': 'Rejoignez des clubs et participez aux activités',
        'color': Colors.orange,
      },
    ];

    return PageView.builder(
      controller: _featurePageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: features.length + 1,
      itemBuilder: (context, index) {
        if (index < features.length) {
          final feature = features[index];
          return _buildFeatureTutorialCard(
            icon: feature['icon'] as IconData,
            title: feature['title'] as String,
            description: feature['description'] as String,
            color: feature['color'] as Color,
            featureIndex: index,
            totalFeatures: features.length,
          );
        } else {
          return _buildCompletionCard();
        }
      },
    );
  }

  Widget _buildFeatureTutorialCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required int featureIndex,
    required int totalFeatures,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Column(
        children: [
          // Large animated icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
              ),
              border: Border.all(
                color: color.withOpacity(0.5),
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              size: 60,
              color: color,
            ),
          ),
          const SizedBox(height: 40),

          // Title
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Description
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 60),

          // Mini progress indicator for features
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              totalFeatures,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: index == featureIndex ? 24 : 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: index == featureIndex
                      ? color
                      : Colors.white.withOpacity(0.2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 60),

          // Navigation buttons
          Row(
            children: [
              Expanded(
                child: _buildButton(
                  label: 'Précédent',
                  onPressed: () {
                    _featurePageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  isPrimary: false,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildButton(
                  label: featureIndex == totalFeatures - 1 ? 'Terminer' : 'Suivant',
                  onPressed: () {
                    if (featureIndex == totalFeatures - 1) {
                      _featurePageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      _featurePageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1a1a2e), Color(0xFF16213e)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success animation
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.green[400]!, Colors.green[600]!],
                  ),
                ),
                child: const Icon(
                  Icons.check,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),

              Text(
                'Bienvenue!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Votre profil est prêt. Commencez à explorer ESTSB Connect !',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 60),

              _buildButton(
                label: _isLoading ? 'Chargement...' : 'Commencer',
                onPressed: _isLoading ? () {} : _completeOnboarding,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required VoidCallback? onPressed,
    bool isPrimary = true,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: isPrimary
            ? LinearGradient(
                colors: [Colors.blue[400]!, Colors.blue[600]!],
              )
            : null,
        color: isPrimary ? null : Colors.white.withOpacity(0.1),
        border: !isPrimary
            ? Border.all(color: Colors.white.withOpacity(0.2), width: 1.5)
            : null,
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}