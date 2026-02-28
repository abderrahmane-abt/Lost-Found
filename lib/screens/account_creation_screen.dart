import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_input.dart';
import 'home_screen.dart';

class AccountCreationScreen extends StatefulWidget {
  const AccountCreationScreen({super.key});

  @override
  _AccountCreationScreenState createState() => _AccountCreationScreenState();
}

class _AccountCreationScreenState extends State<AccountCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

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
  bool _isLoading = false;

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final emailExists = await userProvider.checkIfUserExists(_emailController.text);
    if (emailExists) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An account with this email already exists.'), backgroundColor: Colors.red),
        );
        setState(() => _isLoading = false);
      }
      return;
    }

    final newUser = UserModel(
      id: const Uuid().v4(),
      fullName: _fullNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      major: _selectedMajor!,
      year: _selectedYear!,
    );

    await userProvider.signUp(newUser);

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [AppColors.backgroundDark, const Color(0xFF020617)]
                : [AppColors.primary.withOpacity(0.1), AppColors.background],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  Text('Join the Community', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('Create your account to get started.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
                  const SizedBox(height: 40),
                  GlassInput(
                    controller: _fullNameController,
                    hintText: 'Full Name',
                    prefixIcon: const Icon(Icons.person_outline),
                    validator: (value) => value!.isEmpty ? 'Please enter your full name' : null,
                  ),
                  const SizedBox(height: 16),
                  GlassInput(
                    controller: _emailController,
                    hintText: 'UCD Email',
                    prefixIcon: const Icon(Icons.email_outlined),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || !value.endsWith('@ucd.ac.ma')) {
                        return 'Email must end with @ucd.ac.ma';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildGlassDropdown<String>(
                    value: _selectedMajor,
                    hintText: 'Major',
                    prefixIcon: const Icon(Icons.school_outlined),
                    items: _majors
                        .map((major) => DropdownMenuItem(
                            value: major,
                            child: Text(
                              major,
                              overflow: TextOverflow.ellipsis,
                            )))
                        .toList(),
                    onChanged: (newValue) => setState(() => _selectedMajor = newValue),
                    validator: (value) => value == null ? 'Please select your major' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildGlassDropdown<String>(
                    value: _selectedYear,
                    hintText: 'Year',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    items: _years.map((year) => DropdownMenuItem(value: year, child: Text(year))).toList(),
                    onChanged: (newValue) => setState(() => _selectedYear = newValue),
                    validator: (value) => value == null ? 'Please select your year' : null,
                  ),
                  const SizedBox(height: 16),
                  GlassInput(
                    controller: _passwordController,
                    hintText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    obscureText: true,
                    validator: (value) => (value?.length ?? 0) < 6 ? 'Password must be at least 6 characters' : null,
                  ),
                  const SizedBox(height: 16),
                  GlassInput(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    obscureText: true,
                    validator: (value) => value != _passwordController.text ? 'Passwords do not match' : null,
                  ),
                  const SizedBox(height: 32),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: _createAccount,
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                          child: const Text('Create Account'),
                        ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Already have an account? Log in'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassDropdown<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
    required String? Function(T?)? validator,
    required String hintText,
    required Widget prefixIcon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white12 : Colors.black12;
    final fill = isDark ? Colors.white10 : Colors.white70;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            validator: validator,
            dropdownColor: isDark ? AppColors.surfaceDark : AppColors.surface,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: prefixIcon,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 14).copyWith(left: 12),
            ),
          ),
        ),
      ),
    );
  }
}
