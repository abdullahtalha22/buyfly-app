// lib/features/home/change_password_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '/core/theme/theme_provider.dart';
import '../auth/login_screen.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return Container(
      decoration: themeProvider.backgroundDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: theme.iconColor),
          title: ShaderMask(
            shaderCallback: (bounds) =>
                themeProvider.accentGradient.createShader(bounds),
            child: Text(
              "Change Password",
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 30),
                _buildPasswordField(
                  label: "Current Password",
                  controller: _currentPasswordController,
                  themeProvider: themeProvider,
                ),
                const SizedBox(height: 20),
                _buildPasswordField(
                  label: "New Password",
                  controller: _newPasswordController,
                  themeProvider: themeProvider,
                ),
                const SizedBox(height: 20),
                _buildPasswordField(
                  label: "Confirm New Password",
                  controller: _confirmPasswordController,
                  themeProvider: themeProvider,
                ),
                const SizedBox(height: 40),
                _isLoading
                    ? CircularProgressIndicator(color: theme.accentColor)
                    : _buildButton(
                  title: "Update Password",
                  onTap: _handleChangePassword,
                  themeProvider: themeProvider,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required ThemeProvider themeProvider,
  }) {
    final theme = themeProvider.currentTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: theme.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            gradient: themeProvider.cardGradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.accentGradient[1].withOpacity(0.4),
              width: 1.2,
            ),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: _obscure,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please enter your password";
              }
              return null;
            },
            style: GoogleFonts.poppins(
              color: theme.primaryText,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                  color: theme.iconColor,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: InputBorder.none,
              hintText: label,
              hintStyle: GoogleFonts.poppins(color: theme.secondaryText),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButton({
    required String title,
    required VoidCallback onTap,
    required ThemeProvider themeProvider,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: themeProvider.buttonGradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Future<void> _handleChangePassword() async {
    if (!_formKey.currentState!.validate()) return;
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.black87,
          content: Text(
            "New passwords do not match ⚠️",
            style: GoogleFonts.poppins(color: Colors.white),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Re-authenticate user with current password before updating
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: _currentPasswordController.text,
        );

        await user.reauthenticateWithCredential(credential);

        // Update password
        await user.updatePassword(_newPasswordController.text);

        // Show success message BEFORE navigation
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.black87,
              content: Text(
                "Password updated successfully! Logging out... ✅",
                style: GoogleFonts.poppins(color: Colors.white),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }

        // Wait briefly for snackbar
        await Future.delayed(const Duration(milliseconds: 500));

        // Sign out the user
        await FirebaseAuth.instance.signOut();

        // Navigate to login screen and clear all routes
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);

      String errorMessage;
      if (e.code == 'wrong-password') {
        errorMessage = "Current password is incorrect ⚠️";
      } else if (e.code == 'weak-password') {
        errorMessage = "New password is too weak ⚠️";
      } else if (e.code == 'requires-recent-login') {
        errorMessage = "Please log in again before changing password ⚠️";
      } else {
        errorMessage = "Error: ${e.message}";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.black87,
            content: Text(
              errorMessage,
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.black87,
            content: Text(
              "Error: ${e.toString()}",
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}