// lib/features/auth/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'login_screen.dart';
import '../../core/theme/theme_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  double _passwordStrength = 0.0;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool hasUppercase = false;
  bool hasNumber = false;
  bool hasSpecialChar = false;
  bool hasMinLength = false;

  late AnimationController _animationController;
  late Animation<double> _strengthAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _strengthAnimation = Tween<double>(begin: 0, end: 0).animate(_animationController);
  }

  void _checkPassword(String value) {
    setState(() {
      hasUppercase = RegExp(r'[A-Z]').hasMatch(value);
      hasNumber = RegExp(r'[0-9]').hasMatch(value);
      hasSpecialChar = RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value);
      hasMinLength = value.length >= 7;
    });

    double newStrength = 0;
    if (hasUppercase) newStrength += 0.25;
    if (hasNumber) newStrength += 0.25;
    if (hasSpecialChar) newStrength += 0.25;
    if (hasMinLength) newStrength += 0.25;

    _animationController.stop();
    _strengthAnimation = Tween<double>(
      begin: _passwordStrength,
      end: newStrength,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward(from: 0);
    _passwordStrength = newStrength;
  }

  String _getStrengthLabel() {
    if (_passwordStrength == 0) return "Very Weak";
    if (_passwordStrength <= 0.4) return "Weak";
    if (_passwordStrength <= 0.7) return "Medium";
    return "Strong";
  }

  Color _getStrengthColor() {
    if (_passwordStrength <= 0.4) return Colors.redAccent;
    if (_passwordStrength <= 0.7) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Enter your password";
    if (!hasMinLength || !hasUppercase || !hasNumber || !hasSpecialChar) {
      return "Please complete all password requirements";
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return "Confirm your password";
    if (value != _passwordController.text) return "Passwords do not match";
    return null;
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      await _auth.currentUser?.updateDisplayName(_nameController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created successfully!')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Signup failed')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // 🎨 Use ThemeProvider for dynamic theming
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        height: size.height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: themeProvider.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Lottie.asset(
                  'assets/lottie/signup.json',
                  height: size.height * 0.18,
                ),
                ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return themeProvider.accentGradient.createShader(bounds);
                  },
                  child: Text(
                    "Create Account",
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  "Sign up to get started",
                  style: GoogleFonts.poppins(
                    color: theme.secondaryText,
                    fontSize: 14,
                  ),
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(_nameController, "Full Name", Icons.person,
                              (v) => v!.isEmpty ? "Enter your full name" : null, theme),
                      const SizedBox(height: 8),
                      _buildTextField(_emailController, "Email", Icons.email_outlined,
                              (v) {
                            if (v == null || v.isEmpty) return "Enter your email";
                            if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(v)) {
                              return "Enter a valid email";
                            }
                            return null;
                          }, theme),
                      const SizedBox(height: 8),
                      _passwordField(theme),
                      const SizedBox(height: 8),
                      _confirmPasswordField(theme),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedBuilder(
                      animation: _strengthAnimation,
                      builder: (context, child) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              value: _strengthAnimation.value,
                              color: _getStrengthColor(),
                              backgroundColor: theme.secondaryText.withOpacity(0.3),
                              minHeight: 5,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getStrengthLabel(),
                              style: GoogleFonts.poppins(
                                color: _getStrengthColor(),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    _buildRequirement("At least 1 uppercase letter", hasUppercase, theme),
                    _buildRequirement("At least 1 number", hasNumber, theme),
                    _buildRequirement("At least 1 special character", hasSpecialChar, theme),
                    _buildRequirement("Minimum 7 characters", hasMinLength, theme),
                  ],
                ),
                _gradientButton(
                  text: _isLoading ? "Please Wait..." : "Sign Up",
                  onTap: _isLoading ? null : _registerUser,
                  themeProvider: themeProvider,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account?",
                      style: GoogleFonts.poppins(color: theme.secondaryText, fontSize: 13),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      child: Text(
                        "Login",
                        style: GoogleFonts.poppins(
                          color: theme.accentColor,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _passwordField(theme) {
    return TextFormField(
      controller: _passwordController,
      obscureText: !_isPasswordVisible,
      onChanged: _checkPassword,
      style: TextStyle(color: theme.primaryText),
      decoration: _inputDecoration("Password", Icons.lock_outline, theme).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: theme.iconColor,
          ),
          onPressed: () =>
              setState(() => _isPasswordVisible = !_isPasswordVisible),
        ),
      ),
      validator: _validatePassword,
    );
  }

  Widget _confirmPasswordField(theme) {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: !_isConfirmPasswordVisible,
      style: TextStyle(color: theme.primaryText),
      decoration: _inputDecoration("Confirm Password", Icons.verified_user_outlined, theme)
          .copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: theme.iconColor,
          ),
          onPressed: () => setState(() =>
          _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
        ),
      ),
      validator: _validateConfirmPassword,
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon, theme) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: theme.iconColor),
      labelStyle: TextStyle(color: theme.secondaryText),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: theme.secondaryText.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: theme.accentColor, width: 1.5),
      ),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label,
      IconData icon,
      String? Function(String?) validator,
      theme,
      ) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: theme.primaryText),
      decoration: _inputDecoration(label, icon, theme),
      validator: validator,
    );
  }

  Widget _buildRequirement(String text, bool met, theme) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle : Icons.radio_button_unchecked,
          color: met ? Colors.greenAccent : theme.secondaryText,
          size: 16,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.poppins(
            color: met ? Colors.greenAccent : theme.secondaryText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _gradientButton({
    required String text,
    required VoidCallback? onTap,
    required ThemeProvider themeProvider,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      splashColor: Colors.white24,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: themeProvider.buttonGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}