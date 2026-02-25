import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // Uncomment after running flutter gen-l10n
import '../../../state/auth_controller.dart';
import '../../../core/constants/colors.dart';
import 'signup_page.dart';
import '../home/home_page.dart';
import '../../widgets/custom_input.dart';
import '../../widgets/custom_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Note: Use AppLocalizations.of(context)! in real app, using hardcoded strings for demo based on arb
    final authController = Provider.of<AuthController>(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              
              // Logo (asset) — widened to accommodate wide images
              SizedBox(
                width: 400,
                height: 80,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: Image.asset(
                    'assets/images/connect.png', // Corrected asset path to match provided file
                    fit: BoxFit.contain, // Use contain to ensure the full logo is visible
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.primary,
                      child: const Center(child: Text('C', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold))),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Headers
              const Text(
                "Bienvenue",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Connectez-vous à votre compte étudiant",
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 30),

              // Tabs (Email vs Card)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildTab(
                      context,
                      title: "Email",
                      icon: Icons.email_outlined,
                      isSelected: authController.authMethod == AuthMethod.email,
                      onTap: () => authController.setAuthMethod(AuthMethod.email),
                    ),
                    _buildTab(
                      context,
                      title: "Carte Étudiant",
                      icon: Icons.badge_outlined,
                      isSelected: authController.authMethod == AuthMethod.card,
                      onTap: () => authController.setAuthMethod(AuthMethod.card),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Form Content
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: authController.authMethod == AuthMethod.email
                    ? _buildEmailForm(authController)
                    : _buildCardScanner(context),
              ),
              
              const SizedBox(height: 20),

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Pas encore de compte? ", style: TextStyle(color: AppColors.textSecondary)),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupPage()));
                    },
                    child: const Text(
                      "S'inscrire",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, {required String title, required IconData icon, required bool isSelected, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailForm(AuthController controller) {
    return Column(
      key: const ValueKey('emailForm'),
      children: [
        CustomInput(
          label: "Email Universitaire",
          hint: "etudiant@ucd.ac.ma",
          icon: Icons.alternate_email,
          controller: _emailController,
        ),
        const SizedBox(height: 16),
        CustomInput(
          label: "Mot de passe",
          hint: "••••••••",
          icon: Icons.lock_outline,
          isPassword: true,
          controller: _passwordController,
        ),
        const SizedBox(height: 16),
        
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: controller.rememberMe,
                  activeColor: AppColors.primary,
                  onChanged: controller.toggleRememberMe,
                ),
                const Text("Se souvenir de moi", style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12.0),
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () {
                  // TODO: Navigate to forgot password screen
                },
                child: const Text("Mot de passe oublié?", style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            )
          ],
        ),
        const SizedBox(height: 24),
        CustomButton(
          text: "Se connecter",
          isLoading: controller.isLoading,
          onPressed: () async {
            bool success = await controller.login(_emailController.text.trim(), _passwordController.text.trim());
            // After a successful login, the Consumer<AuthController> in main.dart
            // will automatically navigate to the correct page (Onboarding or Home).
            // No explicit navigation is needed here.
            if (!success && mounted) {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Email ou mot de passe incorrect"), backgroundColor: Colors.red));
            }
          },
        ),
      ],
    );
  }

  Widget _buildCardScanner(BuildContext context) {
    return Container(
      key: const ValueKey('scanner'),
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, style: BorderStyle.solid), // In real app, use dashed border package
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: const Icon(Icons.qr_code_scanner, size: 32, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          const Text(
            "Placez votre carte étudiant\ndevant la caméra",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text("Activer la caméra"),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          )
        ],
      ),
    );
  }
}
