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
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType == PostType.found && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('An image is required for "Found" items.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final user = context.read<UserProvider>().currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to post.')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final newPost = PostModel(
      id: '',
      type: _selectedType,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      floor: _selectedFloor!,
      room: _selectedRoom!,
      localImagePath: _selectedImage?.path,
      author: user,
      status: PostStatus.pending,
      timestamp: DateTime.now(),
    );

    try {
      final created = await context.read<PostProvider>().createPost(newPost);

      if (!mounted) return;

      // Pop back to home screen with a success flag
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create post: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publier une annonce'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Type d\'annonce'),
              const SizedBox(height: 8),
              ToggleButtons(
                isSelected: [_selectedType == PostType.lost, _selectedType == PostType.found],
                onPressed: (index) {
                  setState(() {
                    _selectedType = index == 0 ? PostType.lost : PostType.found;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                selectedColor: Colors.white,
                fillColor: _selectedType == PostType.lost ? AppColors.lost : AppColors.found,
                children: const [
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('🔴 PERDU')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('🟢 TROUVÉ')),
                ],
              ),
              const SizedBox(height: 24),
              _buildLabel('Titre'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(hintText: 'Ex: Clés de voiture'),
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),
              _buildLabel('Description'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(hintText: 'Donnez plus de détails...'),
                maxLines: 4,
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 24),
              _buildLabel('Image (obligatoire si "Trouvé")'),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).inputDecorationTheme.fillColor,
                    border: Border.all(color: Theme.of(context).dividerColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Image.file(_selectedImage!, fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: Theme.of(context).hintColor, size: 32),
                            const SizedBox(height: 8),
                            Text('Ajouter une photo', style: TextStyle(color: Theme.of(context).hintColor)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              _buildLabel('Lieu (Étage)'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedFloor,
                hint: const Text('Sélectionner un étage'),
                items: floors.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                onChanged: _onFloorChanged,
                validator: (v) => v == null ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),
              _buildLabel('Lieu (Salle/Zone)'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedRoom,
                hint: const Text('Sélectionner une salle'),
                items: _availableRooms.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (v) => setState(() => _selectedRoom = v),
                validator: (v) => v == null ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Publier'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    );
  }
}