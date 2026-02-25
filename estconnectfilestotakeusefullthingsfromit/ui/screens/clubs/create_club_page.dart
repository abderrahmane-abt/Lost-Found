import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_input.dart';

class CreateClubPage extends StatefulWidget {
  const CreateClubPage({super.key});

  @override
  State<CreateClubPage> createState() => _CreateClubPageState();
}

class _CreateClubPageState extends State<CreateClubPage> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _category = 'Tech';
  final String _color = 'blue';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Créer un Club", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue, width: 2),
                ),
                child: const Icon(Icons.add_a_photo, size: 40, color: Colors.blue),
              ),
            ),
            const SizedBox(height: 32),
            CustomInput(label: "Nom du Club", hint: "Ex: Club Robotique", controller: _nameController, icon: Icons.group_work),
            const SizedBox(height: 20),
            const Text("Catégorie", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppColors.inputBg, borderRadius: BorderRadius.circular(10)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _category,
                  isExpanded: true,
                  items: ['Tech', 'Sport', 'Culture', 'Gaming'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
              ),
            ),
            const SizedBox(height: 40),
            CustomButton(text: "Créer le Club", onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }
}