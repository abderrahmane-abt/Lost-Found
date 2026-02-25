import 'package:estsb_connect/state/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/enums/user_role.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  int _versionTapCount = 0;
  bool _isDevMode = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  String _getRoleName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return "Administrateur";
      case UserRole.majorChef:
        return "Responsable de Filière";
      case UserRole.student:
        return "Étudiant";
    }
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return const Color(0xFFF59E0B);
      case UserRole.majorChef:
        return AppColors.primary;
      case UserRole.student:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);
    final user = authController.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Modern App Bar with Profile Header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  customBorder: const CircleBorder(),
                  child: const Icon(Icons.arrow_back_rounded, color: AppColors.textMain),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildProfileHeader(user),
            ),
          ),

          // Settings Content
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeController,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileSection(user),
                    const SizedBox(height: 16),
                    _buildAccountSection(user),
                    const SizedBox(height: 16),
                    _buildAcademicSection(user),
                    const SizedBox(height: 16),
                    _buildPreferencesSection(),
                    const SizedBox(height: 16),
                    _buildPrivacySection(),
                    const SizedBox(height: 16),
                    _buildNotificationsSection(),
                    const SizedBox(height: 16),
                    _buildAboutSection(),
                    if (_isDevMode) ...[
                      const SizedBox(height: 16),
                      _buildDevSection(),
                    ],
                    const SizedBox(height: 16),
                    _buildDangerZone(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(user) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Cover Photo
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _getRoleColor(user.role).withOpacity(0.8),
                _getRoleColor(user.role).withOpacity(0.4),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: -30,
                left: -30,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Edit Cover Button
        Positioned(
          top: 60,
          right: 16,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showImagePicker(context, isAvatar: false);
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Modifier',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Profile Info
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
            child: Row(
              children: [
                // Avatar
                Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundImage: user.avatarUrl.startsWith('http') 
                          ? NetworkImage(user.avatarUrl) as ImageProvider
                          : AssetImage(user.avatarUrl),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getRoleColor(user.role),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getRoleName(user.role),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileSection(user) {
    return _buildSection(
      title: '👤 Profil',
      icon: Icons.person_rounded,
      children: [
        _buildSettingItem(
          icon: Icons.edit_rounded,
          title: 'Modifier le profil',
          subtitle: 'Nom, bio, informations personnelles',
          onTap: () {
            HapticFeedback.lightImpact();
            _showEditProfileModal(context);
          },
        ),
        _buildSettingItem(
          icon: Icons.photo_library_rounded,
          title: 'Photos de profil',
          subtitle: 'Changer l\'avatar et la couverture',
          onTap: () {
            HapticFeedback.lightImpact();
            _showPhotoOptionsModal(context);
          },
        ),
      ],
    );
  }

  Widget _buildAccountSection(user) {
    return _buildSection(
      title: '🔐 Compte',
      icon: Icons.security_rounded,
      children: [
        _buildInfoItem('Email', user.email),
        _buildInfoItem('N° Apogée', user.apogee),
        const Divider(height: 24),
        _buildSettingItem(
          icon: Icons.password_rounded,
          title: 'Changer le mot de passe',
          subtitle: 'Modifier votre mot de passe actuel',
          onTap: () {
            HapticFeedback.lightImpact();
            _showChangePasswordModal(context);
          },
        ),
      ],
    );
  }

  Widget _buildAcademicSection(user) {
    return _buildSection(
      title: '🎓 Informations Académiques',
      icon: Icons.school_rounded,
      children: [
        _buildInfoItem('Filière', user.major),
        _buildInfoItem('Année', user.year),
        _buildInfoItem('Diplôme', user.diploma),
        const Divider(height: 24),
        _buildSettingItem(
          icon: Icons.calendar_month_rounded,
          title: 'Année universitaire',
          subtitle: '2024-2025',
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildPreferencesSection() {
    return _buildSection(
      title: '⚙️ Préférences',
      icon: Icons.tune_rounded,
      children: [
        _buildSettingItem(
          icon: Icons.language_rounded,
          title: 'Langue',
          subtitle: 'Français',
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _buildSettingItem(
          icon: Icons.dark_mode_rounded,
          title: 'Thème',
          subtitle: 'Clair',
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          onTap: () {
            HapticFeedback.lightImpact();
            _showThemeSelector(context);
          },
        ),
      ],
    );
  }

  Widget _buildPrivacySection() {
    return _buildSection(
      title: '🔒 Confidentialité',
      icon: Icons.lock_rounded,
      children: [
        _buildSettingItem(
          icon: Icons.visibility_rounded,
          title: 'Profil public',
          subtitle: 'Visible par tous les étudiants',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: AppColors.primary,
          ),
        ),
        _buildSettingItem(
          icon: Icons.online_prediction_rounded,
          title: 'Statut en ligne',
          subtitle: 'Afficher quand je suis actif',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: AppColors.primary,
          ),
        ),
        _buildSettingItem(
          icon: Icons.message_rounded,
          title: 'Messages privés',
          subtitle: 'Tout le monde peut m\'envoyer un message',
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _buildSettingItem(
          icon: Icons.block_rounded,
          title: 'Comptes bloqués',
          subtitle: 'Gérer la liste des comptes bloqués',
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
      ],
    );
  }

  Widget _buildNotificationsSection() {
    return _buildSection(
      title: '🔔 Notifications',
      icon: Icons.notifications_rounded,
      children: [
        _buildSettingItem(
          icon: Icons.announcement_rounded,
          title: 'Annonces de l\'école',
          subtitle: 'Ne peut pas être désactivé',
          trailing: Switch.adaptive(
            value: true,
            onChanged: null,
            activeColor: AppColors.primary,
          ),
        ),
        _buildSettingItem(
          icon: Icons.person_add_rounded,
          title: 'Nouveaux abonnés',
          subtitle: 'Recevoir une notification',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: AppColors.primary,
          ),
        ),
        _buildSettingItem(
          icon: Icons.comment_rounded,
          title: 'Commentaires',
          subtitle: 'Sur vos publications',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: AppColors.primary,
          ),
        ),
        _buildSettingItem(
          icon: Icons.thumb_up_rounded,
          title: 'Réactions',
          subtitle: 'J\'aime et autres réactions',
          trailing: Switch.adaptive(
            value: false,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: AppColors.primary,
          ),
        ),
        _buildSettingItem(
          icon: Icons.alternate_email_rounded,
          title: 'Mentions',
          subtitle: 'Quand quelqu\'un vous mentionne',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: AppColors.primary,
          ),
        ),
        _buildSettingItem(
          icon: Icons.event_rounded,
          title: 'Événements',
          subtitle: 'Rappels d\'événements',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return _buildSection(
      title: 'ℹ️ À propos',
      icon: Icons.info_rounded,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _versionTapCount++;
              if (_versionTapCount == 7) {
                HapticFeedback.heavyImpact();
                _isDevMode = true;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.developer_mode_rounded, color: Colors.white),
                        SizedBox(width: 12),
                        Text('🛠️ Mode Développeur Activé !'),
                      ],
                    ),
                    backgroundColor: Colors.red.shade600,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                // Simplified Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.school_rounded, size: 40, color: AppColors.primary),
                ),
                const SizedBox(height: 16),
                const Text(
                  'ESTSB Connect',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Version 1.0.2',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Développé par Aboutalib Abderrahmane',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildSettingItem(
          icon: Icons.description_rounded,
          title: 'Conditions d\'utilisation',
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _buildSettingItem(
          icon: Icons.privacy_tip_rounded,
          title: 'Politique de confidentialité',
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _buildSettingItem(
          icon: Icons.help_rounded,
          title: 'Centre d\'aide',
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _buildSettingItem(
          icon: Icons.email_rounded,
          title: 'Contacter le support',
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _buildSettingItem(
          icon: Icons.star_rounded,
          title: 'Noter l\'application',
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            '© 2025 École Supérieure de Technologie\nSidi Bennour',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDevSection() {
    return _buildSection(
      title: '🛠️ Mode Développeur',
      icon: Icons.code_rounded,
      color: Colors.red,
      children: [
        _buildSettingItem(
          icon: Icons.bug_report_rounded,
          title: 'Logs de débogage',
          subtitle: 'Afficher les logs console',
          trailing: Switch.adaptive(
            value: false,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: Colors.red,
          ),
        ),
        _buildSettingItem(
          icon: Icons.storage_rounded,
          title: 'Base de données',
          subtitle: 'Réinitialiser les données locales',
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _buildSettingItem(
          icon: Icons.speed_rounded,
          title: 'Performance',
          subtitle: 'Afficher FPS et métriques',
          trailing: Switch.adaptive(
            value: false,
            onChanged: (value) {
              HapticFeedback.selectionClick();
            },
            activeColor: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildDangerZone() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.warning_rounded, color: Colors.red.shade700, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'Zone de danger',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Ces actions sont irréversibles et entraîneront la suppression définitive de vos données.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                HapticFeedback.heavyImpact();
                _showDeleteAccountDialog(context);
              },
              icon: const Icon(Icons.delete_forever_rounded),
              label: const Text('Supprimer mon compte'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: BorderSide(color: Colors.red.shade400, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    Color? color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color ?? AppColors.textMain,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMain,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textMain,
            ),
          ),
        ],
      ),
    );
  }

  void _showImagePicker(BuildContext context, {required bool isAvatar}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isAvatar ? 'Photo de profil' : 'Photo de couverture',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildImageOption(Icons.camera_alt_rounded, 'Prendre une photo', () {}),
              _buildImageOption(Icons.photo_library_rounded, 'Choisir depuis la galerie', () {}),
              if (isAvatar)
                _buildImageOption(Icons.delete_rounded, 'Supprimer la photo', () {}, isDestructive: true),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageOption(IconData icon, String label, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : AppColors.textMain),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDestructive ? Colors.red : AppColors.textMain,
        ),
      ),
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(context);
        onTap();
      },
    );
  }

  void _showEditProfileModal(BuildContext context) {
    final authController = Provider.of<AuthController>(context, listen: false);
    final user = authController.currentUser!;
    final nameController = TextEditingController(text: user.fullName);
    final bioController = TextEditingController(text: user.bio);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.edit_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Modifier le profil',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEditField('Nom complet', nameController),
                    const SizedBox(height: 20),
                    _buildEditField('Bio', bioController, maxLines: 4),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      HapticFeedback.heavyImpact();
                      await authController.updateProfile({
                        'full_name': nameController.text,
                        'bio': bioController.text,
                      });
                      
                      if (context.mounted) {
                        Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Row(
                                children: [
                                  Icon(Icons.check_circle_rounded, color: Colors.white),
                                  SizedBox(width: 12),
                                  Text('Profil mis à jour avec succès !'),
                                ],
                              ),
                              backgroundColor: Colors.green.shade600,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                      }
                    } catch (e) {
                      if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Erreur: ${e.toString()}')),
                          );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: authController.isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Enregistrer',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  void _showPhotoOptionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Photos de profil',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _buildImageOption(Icons.account_circle_rounded, 'Changer la photo de profil', () {
                Navigator.pop(context);
                _showImagePicker(context, isAvatar: true);
              }),
              _buildImageOption(Icons.image_rounded, 'Changer la couverture', () {
                Navigator.pop(context);
                _showImagePicker(context, isAvatar: false);
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showThemeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Choisir un thème',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _buildThemeOption(Icons.light_mode_rounded, 'Clair', true),
              _buildThemeOption(Icons.dark_mode_rounded, 'Sombre', false),
              _buildThemeOption(Icons.brightness_auto_rounded, 'Automatique', false),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(IconData icon, String label, bool isSelected) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isSelected ? AppColors.primary : Colors.grey.shade600),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          color: isSelected ? AppColors.primary : AppColors.textMain,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
          : null,
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.pop(context);
      },
    );
  }

  void _showChangePasswordModal(BuildContext context) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.red.shade400, Colors.red.shade600],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.password_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Changer le mot de passe',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildEditField('Mot de passe actuel', currentController),
                    const SizedBox(height: 20),
                    _buildEditField('Nouveau mot de passe', newController),
                    const SizedBox(height: 20),
                    _buildEditField('Confirmer le mot de passe', confirmController),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Colors.white),
                            SizedBox(width: 12),
                            Text('Mot de passe modifié avec succès !'),
                          ],
                        ),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Modifier le mot de passe',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.warning_rounded, color: Colors.red.shade700),
            ),
            const SizedBox(width: 12),
            const Text('Supprimer le compte'),
          ],
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer définitivement votre compte ? Cette action est irréversible et toutes vos données seront perdues.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Show confirmation of request sent
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.send_rounded, color: Colors.blue.shade700),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Demande envoyée', style: TextStyle(fontSize: 18))),
                    ],
                  ),
                  content: const Text(
                    'Votre demande de suppression a été envoyée à l\'administrateur. Elle sera traitée dans les plus brefs délais.',
                    style: TextStyle(height: 1.5),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Demande de suppression annulée'),
                            backgroundColor: Colors.orange.shade600,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      child: const Text('ANNULER LA DEMANDE', style: TextStyle(color: Colors.grey)),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('OK', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}