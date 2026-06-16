import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_buyer_appp/providers/auth_provider.dart';
import 'package:ecommerce_buyer_appp/core/utils/validators.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.black, // Sleek base
      body: Stack(
        children: [
          // LUXURY GLOWING BACKGROUND (Mirroring Login)
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF4776E6).withOpacity(0.3),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF4776E6).withOpacity(0.2), blurRadius: 100, spreadRadius: 50),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8E54E9).withOpacity(0.3),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF8E54E9).withOpacity(0.2), blurRadius: 100, spreadRadius: 50),
                ],
              ),
            ),
          ),

          // CONTENT
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // BRANDING
                    const Text(
                      "Elevate Your Shopping",
                      style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.5, height: 1.1),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Create your account to unlock premium features and personalized curation.",
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16, fontWeight: FontWeight.w500, height: 1.4),
                    ),
                    const SizedBox(height: 40),

                    // GLASSMORPHIC FORM CARD
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.07),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                // NAME FIELD (Modern Pill)
                                _buildPillField(
                                  controller: _nameController,
                                  hintText: "Full Name",
                                  icon: Icons.person_outline_rounded,
                                  validator: Validators.validateName,
                                ),
                                const SizedBox(height: 16),

                                // EMAIL FIELD (Modern Pill)
                                _buildPillField(
                                  controller: _emailController,
                                  hintText: "Email Address",
                                  icon: Icons.email_outlined,
                                  validator: Validators.validateEmail,
                                ),
                                const SizedBox(height: 16),

                                // PASSWORD FIELD (Modern Pill)
                                _buildPillField(
                                  controller: _passwordController,
                                  hintText: "Create Secure Password",
                                  icon: Icons.lock_outline_rounded,
                                  obscureText: !_isPasswordVisible,
                                  validator: Validators.validatePassword,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                      color: Colors.white38,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                  ),
                                ),
                                const SizedBox(height: 32),

                                // LUXURY SIGNUP BUTTON
                                SizedBox(
                                  width: double.infinity,
                                  height: 60,
                                  child: ElevatedButton(
                                    onPressed: authProvider.isLoading ? null : _handleSignUp,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black,
                                      disabledBackgroundColor: Colors.white24,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      elevation: 0,
                                    ),
                                    child: authProvider.isLoading
                                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.black87))
                                        : const Text("Join Platform", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // BACK TO LOGIN
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                            children: [
                              TextSpan(text: "Already premium? ", style: TextStyle(color: Colors.white.withOpacity(0.5))),
                              const TextSpan(text: "Sign In", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 15),
          prefixIcon: Icon(icon, color: Colors.white38, size: 22),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        ),
      ),
    );
  }

  Future<void> _handleSignUp() async {
    final authProvider = context.read<AuthProvider>();
    if (_formKey.currentState!.validate()) {
      final success = await authProvider.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        name: _nameController.text.trim(),
      );

      if (success) {
        if (mounted) Navigator.pop(context);
      } else if (mounted) {
        final message = authProvider.lastError ?? 'Signup Failed';
        
        // Offering login if email already registered
        if (message.toLowerCase().contains('already registered') || message.toLowerCase().contains('already in use')) {
          _showErrorDialog(message, actionLabel: "Go to Login", onAction: () {
             Navigator.of(context).pop(); // Close dialog
             Navigator.of(context).pop(); // Go back to login
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red.shade900,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          );
        }
      }
    }
  }

  void _showErrorDialog(String message, {required String actionLabel, required VoidCallback onAction}) {
    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: Colors.grey.shade900,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text("Premium Membership", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          content: Text(message, style: TextStyle(color: Colors.white.withOpacity(0.7))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
