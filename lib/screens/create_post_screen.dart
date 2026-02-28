import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../data/mock_data.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactController = TextEditingController();

  PostType _selectedType = PostType.lost;
  String? _selectedFloor;
  String? _selectedRoom;
  List<String> _availableRooms = [];
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _onFloorChanged(String? newFloor) {
    setState(() {
      _selectedFloor = newFloor;
      _selectedRoom = null;
      _availableRooms = newFloor != null ? roomsByFloor[newFloor]! : [];
    });
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType == PostType.found && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Une photo est obligatoire pour un objet trouvé.'),
          backgroundColor: AppColors.lost,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final user = context.read<UserProvider>().currentUser;
    if (user == null) return;

    final newPost = PostModel(
      id: '',
      type: _selectedType,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      floor: _selectedFloor!,
      room: _selectedRoom!,
      localImagePath: _selectedImage?.path,
      contactInfo: _contactController.text.trim().isEmpty
          ? null
          : _contactController.text.trim(),
      author: user,
      status: PostStatus.pending,
      timestamp: DateTime.now(),
    );

    try {
      await context.read<PostProvider>().createPost(newPost);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLost = _selectedType == PostType.lost;
    final activeColor = isLost ? AppColors.lost : AppColors.found;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        title: const Text('Publier une annonce'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            // ── Type selector ────────────────────────────────────────────
            _SectionLabel(text: 'Type d\'annonce'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _TypeButton(
                    label: 'PERDU',
                    icon: Icons.search_off_rounded,
                    color: AppColors.lost,
                    bgColor: isDark
                        ? AppColors.lost.withOpacity(0.15)
                        : AppColors.lostLight,
                    isSelected: isLost,
                    onTap: () =>
                        setState(() => _selectedType = PostType.lost),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeButton(
                    label: 'TROUVÉ',
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.found,
                    bgColor: isDark
                        ? AppColors.found.withOpacity(0.15)
                        : AppColors.foundLight,
                    isSelected: !isLost,
                    onTap: () =>
                        setState(() => _selectedType = PostType.found),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Title ────────────────────────────────────────────────────
            _SectionLabel(text: 'Titre de l\'objet'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Ex : Chargeur MacBook, Sac à dos…',
                prefixIcon:
                    Icon(Icons.label_outline_rounded, size: 18),
              ),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Champ obligatoire' : null,
            ),
            const SizedBox(height: 16),

            // ── Description ──────────────────────────────────────────────
            _SectionLabel(text: 'Description'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Décrivez l\'objet, les circonstances…',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 60),
                  child: Icon(Icons.description_outlined, size: 18),
                ),
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Champ obligatoire' : null,
            ),
            const SizedBox(height: 24),

            // ── Image ────────────────────────────────────────────────────
            Row(
              children: [
                _SectionLabel(text: 'Photo'),
                const SizedBox(width: 6),
                if (_selectedType == PostType.found)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.lostLight,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Text(
                      'Obligatoire',
                      style: TextStyle(
                          fontSize: 10,
                          color: AppColors.lost,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickImage,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.surface,
                  border: Border.all(
                    color: _selectedImage != null
                        ? activeColor
                        : (isDark ? AppColors.borderDark : AppColors.border),
                    width: _selectedImage != null ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _selectedImage != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(_selectedImage!,
                                fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedImage = null),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close_rounded,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.borderDark
                                  : AppColors.divider,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add_photo_alternate_rounded,
                              size: 22,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ajouter une photo',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Depuis votre galerie',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Location ─────────────────────────────────────────────────
            _SectionLabel(text: 'Lieu'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedFloor,
              hint: const Text('Sélectionner un étage'),
              decoration: const InputDecoration(
                prefixIcon:
                    Icon(Icons.apartment_rounded, size: 18),
              ),
              items: floors
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: _onFloorChanged,
              validator: (v) => v == null ? 'Champ obligatoire' : null,
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _availableRooms.isEmpty
                  ? const SizedBox.shrink()
                  : DropdownButtonFormField<String>(
                      key: ValueKey(_selectedFloor),
                      value: _selectedRoom,
                      hint: const Text('Sélectionner une salle / zone'),
                      decoration: const InputDecoration(
                        prefixIcon:
                            Icon(Icons.meeting_room_rounded, size: 18),
                      ),
                      items: _availableRooms
                          .map((r) =>
                              DropdownMenuItem(value: r, child: Text(r)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedRoom = v),
                      validator: (v) => v == null ? 'Champ obligatoire' : null,
                    ),
            ),
            const SizedBox(height: 24),

            // ── Contact (optional) ───────────────────────────────────────
            _SectionLabel(text: 'Contact (optionnel)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: '06 XX XX XX XX',
                prefixIcon:
                    Icon(Icons.phone_outlined, size: 18),
              ),
            ),
          ],
        ),
      ),

      // ── Submit button ─────────────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.dividerDark : AppColors.divider,
            ),
          ),
        ),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: activeColor,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Text('Publier l\'annonce ${isLost ? '🔴' : '🟢'}'),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
        letterSpacing: 0.1,
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? bgColor
              : (isDark ? AppColors.surfaceDark : AppColors.surface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? color
                : (isDark ? AppColors.borderDark : AppColors.border),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isSelected ? color : Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
