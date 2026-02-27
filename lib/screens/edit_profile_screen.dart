import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../widgets/user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;

  String? _selectedMajor;
  final List<String> _majors = [
    'Génie Informatique',
    'Techniques de Management',
    'Génie des Procédés',
    'Génie Industriel et Maintenance',
    'Génie Mécanique et Productique',
  ];

  String? _selectedYear;
  final List<String> _years = ['First Year', 'Second Year'];
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.user.fullName);
    _selectedMajor = widget.user.major;
    _selectedYear = widget.user.year;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    String? finalAvatarPath = widget.user.avatarUrl;
    if (_imageFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = const Uuid().v4() + p.extension(_imageFile!.path);
      final savedImage = await _imageFile!.copy('${appDir.path}/$fileName');
      finalAvatarPath = savedImage.path;
    }

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final updatedUser = UserModel(
      id: widget.user.id,
      fullName: _fullNameController.text,
      email: widget.user.email, // Email is not editable
      password: widget.user.password, // Password is not editable on this screen
      major: _selectedMajor!,
      year: _selectedYear!,
      avatarUrl: finalAvatarPath,
    );

    await userProvider.updateUser(updatedUser);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      _imageFile != null
                          ? CircleAvatar(radius: 50, backgroundImage: FileImage(_imageFile!))
                          : UserAvatar(user: widget.user, radius: 50),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
                        ),
                        child: const Icon(Icons.edit, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) => value!.isEmpty ? 'Please enter your full name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: widget.user.email,
                decoration: const InputDecoration(labelText: 'UCD Email (read-only)'),
                readOnly: true,
                style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedMajor,
                decoration: const InputDecoration(labelText: 'Major'),
                items: _majors.map((major) => DropdownMenuItem(value: major, child: Text(major))).toList(),
                onChanged: (newValue) => setState(() => _selectedMajor = newValue),
                validator: (value) => value == null ? 'Please select your major' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedYear,
                decoration: const InputDecoration(labelText: 'Year'),
                items: _years.map((year) => DropdownMenuItem(value: year, child: Text(year))).toList(),
                onChanged: (newValue) => setState(() => _selectedYear = newValue),
                validator: (value) => value == null ? 'Please select your year' : null,
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveChanges,
                      child: const Text('Save Changes'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}