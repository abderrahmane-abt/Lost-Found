import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../state/auth_controller.dart';
import '../../widgets/glass_input.dart';
import '../../widgets/glass_dropdown.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _yearController = TextEditingController();
  final _cneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Dropdown State
  String? _selectedDiploma;
  String? _selectedMajor;

  // Static Data
  final List<String> _diplomas = ['DUT', 'DBT'];

  // Dynamic Majors Logic
  List<String> get _currentMajors {
    if (_selectedDiploma == 'DBT') {
      return [
        'Cyber Sécurité et Technologie Cloud (CSTC)',
        "l'Ingénierie des Systèmes Informatiques (ISTIW)",
        'Biotechnologies & Digitalisation (BDAPA)'
      ];
    } else if (_selectedDiploma == 'DUT') {
      return [
        'Génie informatique [GI]',
        'Génie equin [GE]',
        'Génie agroenvironnement [GA]',
        'Techniques de management [TM]'
      ];
    }
    return [];
  }

  void _onDiplomaChanged(String? newValue) {
    setState(() {
      _selectedDiploma = newValue;
      _selectedMajor = null; // Reset major when diploma changes
    });
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      // ensure Scaffold adjusts when keyboard appears
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E40AF), Color(0xFF2563EB), Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                // Ensure column takes at least the height of the viewport so
                // content centers when keyboard is hidden, but allows scrolling
                minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.vertical - 24,
              ),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                // Header
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Créer un compte",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Remplissez vos informations académiques",
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 14),

                // --- PERSONAL INFO ---
                Row(
                  children: [
                    Expanded(
                      child: GlassInput(
                        label: "Prénom",
                        hint: "Prénom",
                        controller: _firstNameController,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GlassInput(
                        label: "Nom",
                        hint: "Nom",
                        controller: _lastNameController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                GlassInput(
                  label: "Email Universitaire",
                  hint: "nom.pxxx@ucd.ac.ma",
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 10),

                GlassInput(
                  label: "Mot de passe",
                  hint: "********",
                  controller: _passwordController,
                  isPassword: true,
                ),
                const SizedBox(height: 10),

                GlassInput(
                  label: "Confirmer le mot de passe",
                  hint: "********",
                  controller: _confirmPasswordController,
                  isPassword: true,
                ),
                const SizedBox(height: 10),

                // --- ACADEMIC INFO ---
                GlassDropdown(
                  label: "Diplôme",
                  value: _selectedDiploma,
                  items: _diplomas,
                  onChanged: _onDiplomaChanged,
                ),
                const SizedBox(height: 10),

                // Major Dropdown (Dependent on Diploma)
                GlassDropdown(
                  label: "Filière",
                  value: _selectedMajor,
                  items: _currentMajors,
                  onChanged: (val) => setState(() => _selectedMajor = val),
                ),
                if (_selectedDiploma == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 4, left: 2),
                    child: Text(
                      "* Sélectionnez d'abord un diplôme",
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ),
                const SizedBox(height: 10),

                // Year of Study Input
                GlassInput(
                  label: "Année d'études",
                  hint: "Ex: S1, S2, S3, S4, S5, S6",
                  controller: _yearController,
                ),
                const SizedBox(height: 10),

                // CNE Input
                GlassInput(
                  label: "CNE",
                  hint: "Ex: K12345678",
                  controller: _cneController,
                ),

                const SizedBox(height: 12),

                // Info Box
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white.withOpacity(0.9), size: 18),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "Utilisez votre email universitaire (@ucd.ac.ma) pour vous inscrire",
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: authController.isLoading ? null : () => _handleSubmit(authController),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1E40AF),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: authController.isLoading 
                      ? const CircularProgressIndicator(color: Color(0xFF1E40AF))
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Confirmer l'inscription", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            SizedBox(width: 8),
                            Icon(Icons.check_circle_outline, size: 18)
                          ],
                        ),
                  ),
                ),
              ],
            ), // Column
          ), // IntrinsicHeight
        ), // ConstrainedBox
      ), // SingleChildScrollView
    ), // SafeArea
  ), // Container
); // Scaffold
  }

  void _handleSubmit(AuthController authController) async {
    // 1. Basic Validation
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _yearController.text.isEmpty ||
        _cneController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _selectedDiploma == null ||
        _selectedMajor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs"), backgroundColor: Colors.redAccent),
      );
      return;
    }

    // Password confirmation validation
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Les mots de passe ne correspondent pas"),
            backgroundColor: Colors.redAccent),
      );
      return;
    }
    // 2. Email Validation
    if (!_emailController.text.endsWith('@ucd.ac.ma')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("L'email doit se terminer par @ucd.ac.ma"), backgroundColor: Colors.orange),
      );
      return;
    }

    // 3. Call Controller
    try {
      await authController.signup(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        diploma: _selectedDiploma!,
        major: _selectedMajor!,
        year: _yearController.text.trim(),
        cne: _cneController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      // SUCCESS WINDOW
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text("Félicitations !"),
          ]),
          content: const Text("Votre compte a été créé avec succès. Vous êtes maintenant connecté."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to the root navigator which now shows HomePage
              },
              child: const Text("COMMENCER"),
            ),
          ],
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      // The user prompt mentioned 'user_already_exists'. The actual Supabase message is "User already registered".
      if (e.message.toLowerCase().contains('user already registered')) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(children: [
              Icon(Icons.person_search, color: Colors.blue),
              SizedBox(width: 10),
              Text("Compte existant"),
            ]),
            content: const Text("Un compte avec cet email existe déjà. Voulez-vous vous connecter ?"),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("ANNULER")),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Go back to login page
                },
                child: const Text("SE CONNECTER"),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: ${e.message}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Une erreur inattendue est survenue. Veuillez réessayer."),
            backgroundColor: Colors.red),
      );
    }
  }
}
