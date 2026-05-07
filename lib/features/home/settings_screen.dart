//lib/features/home/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../home/change_password_screen.dart';
import '../auth/login_screen.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Notification preferences
  bool _cartNotifications = true;
  bool _favoriteNotifications = true;
  bool _orderNotifications = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
  }

  Future<void> _loadNotificationPreferences() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('notifications')
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _cartNotifications = data['cart'] ?? true;
          _favoriteNotifications = data['favorite'] ?? true;
          _orderNotifications = data['order'] ?? true;
          _isLoading = false;
        });
      } else {
        await _saveNotificationPreferences();
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error loading notification preferences: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveNotificationPreferences() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('notifications')
          .set({
        'cart': _cartNotifications,
        'favorite': _favoriteNotifications,
        'order': _orderNotifications,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error saving notification preferences: $e");
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final user = _auth.currentUser;
    if (user == null) {
      _showSnack(context, "No user logged in.");
      return;
    }

    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = themeProvider.currentTheme;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardGradient.first,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Delete Account",
          style: GoogleFonts.poppins(
            color: Colors.redAccent,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          "Are you sure you want to permanently delete your account? This will delete all your data including cart, favorites, orders, and notifications. This action cannot be undone.",
          style: GoogleFonts.poppins(color: theme.secondaryText, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text("Cancel",
                style: GoogleFonts.poppins(color: theme.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text("Delete",
                style: GoogleFonts.poppins(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Center(
            child: CircularProgressIndicator(color: theme.accentColor),
          ),
        );
      }

      try {
        final uid = user.uid;
        await _deleteUserData(uid);
        await user.delete();
        await _auth.signOut();

        if (context.mounted) {
          Navigator.pop(context);
        }

        if (context.mounted) {
          _showSnack(context, "Account deleted successfully.");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
          );
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context);
        }

        if (e.toString().contains('requires-recent-login')) {
          _showReauthenticationDialog(context);
        } else {
          _showSnack(context, "Error deleting account: ${e.toString()}");
        }
      }
    }
  }

  Future<void> _deleteUserData(String uid) async {
    try {
      final cartDocs = await _firestore
          .collection('users')
          .doc(uid)
          .collection('cart')
          .get();
      for (var doc in cartDocs.docs) {
        await doc.reference.delete();
      }

      final favDocs = await _firestore
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .get();
      for (var doc in favDocs.docs) {
        await doc.reference.delete();
      }

      final orderDocs = await _firestore
          .collection('users')
          .doc(uid)
          .collection('orders')
          .get();
      for (var doc in orderDocs.docs) {
        await doc.reference.delete();
      }

      final notificationDocs = await _firestore
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .get();
      for (var doc in notificationDocs.docs) {
        await doc.reference.delete();
      }

      final settingsDocs = await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .get();
      for (var doc in settingsDocs.docs) {
        await doc.reference.delete();
      }

      await _firestore.collection('users').doc(uid).delete();
      debugPrint("All user data deleted successfully");
    } catch (e) {
      debugPrint("Error deleting user data: $e");
      rethrow;
    }
  }

  void _showReauthenticationDialog(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = themeProvider.currentTheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardGradient.first,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Reauthentication Required",
          style: GoogleFonts.poppins(
            color: theme.primaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "For security reasons, please sign in again to delete your account.",
              style: GoogleFonts.poppins(color: theme.secondaryText, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              style: GoogleFonts.poppins(color: theme.primaryText),
              decoration: InputDecoration(
                labelText: "Email",
                labelStyle: GoogleFonts.poppins(color: theme.secondaryText),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: theme.secondaryText.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: theme.accentColor),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              style: GoogleFonts.poppins(color: theme.primaryText),
              decoration: InputDecoration(
                labelText: "Password",
                labelStyle: GoogleFonts.poppins(color: theme.secondaryText),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: theme.secondaryText.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: theme.accentColor),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel",
                style: GoogleFonts.poppins(color: theme.secondaryText)),
          ),
          TextButton(
            onPressed: () async {
              final email = emailController.text.trim();
              final password = passwordController.text.trim();

              if (email.isEmpty || password.isEmpty) {
                _showSnack(context, "Please enter both email and password");
                return;
              }

              try {
                final user = _auth.currentUser;
                final credential = EmailAuthProvider.credential(
                  email: email,
                  password: password,
                );

                await user?.reauthenticateWithCredential(credential);
                Navigator.pop(ctx);
                _showSnack(context, "Reauthentication successful. Please try deleting again.");
              } catch (e) {
                Navigator.pop(ctx);
                _showSnack(context, "Reauthentication failed: ${e.toString()}");
              }
            },
            child: Text("Sign In",
                style: GoogleFonts.poppins(color: theme.accentColor)),
          ),
        ],
      ),
    );
  }

  // Helper function to determine if theme is light
  bool _isLightTheme(AppThemeMode mode) {
    return mode == AppThemeMode.cream ||
        mode == AppThemeMode.marble ||
        mode == AppThemeMode.silver ||
        mode == AppThemeMode.pastel ||
        mode == AppThemeMode.pearl ||
        mode == AppThemeMode.lavender;
  }

  void _openThemeSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final themeProvider = Provider.of<ThemeProvider>(context);
        final theme = themeProvider.currentTheme;

        return Container(
          decoration: BoxDecoration(
            gradient: themeProvider.backgroundGradient,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _isLightTheme(themeProvider.currentMode)
                            ? Colors.black26
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ShaderMask(
                      shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
                      child: Text(
                        "Choose Your Theme",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "23 stunning themes to match your style",
                      style: GoogleFonts.poppins(
                        color: theme.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Scrollable theme list
              Flexible(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  shrinkWrap: true,
                  children: [
                    // LIGHT & SOFT THEMES SECTION
                    _buildSectionHeader("Light & Soft Themes", themeProvider.currentMode),
                    const SizedBox(height: 12),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.cream,
                      "Cream Dream",
                      Icons.coffee_outlined,
                      AppTheme.cream,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.marble,
                      "Marble Luxe",
                      Icons.auto_awesome,
                      AppTheme.marble,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.silver,
                      "Silver Chrome",
                      Icons.brightness_7,
                      AppTheme.silver,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.pastel,
                      "Pastel Dreams",
                      Icons.palette,
                      AppTheme.pastel,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.pearl,
                      "Pearl Iridescent",
                      Icons.diamond_outlined,
                      AppTheme.pearl,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.lavender,
                      "Lavender Mist",
                      Icons.cloud_outlined,
                      AppTheme.lavender,
                    ),

                    const SizedBox(height: 24),

                    // DEFAULT THEMES SECTION
                    _buildSectionHeader("Default Themes", themeProvider.currentMode),
                    const SizedBox(height: 12),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.midnight,
                      "Midnight Galaxy",
                      Icons.nightlight_round,
                      AppTheme.midnight,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.sunset,
                      "Sunset Blaze",
                      Icons.wb_twilight,
                      AppTheme.sunset,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.ocean,
                      "Ocean Depths",
                      Icons.water,
                      AppTheme.ocean,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.forest,
                      "Emerald Forest",
                      Icons.forest,
                      AppTheme.forest,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.hologram,
                      "Holographic",
                      Icons.gradient,
                      AppTheme.hologram,
                    ),

                    const SizedBox(height: 24),

                    // DARK & DRAMATIC THEMES SECTION
                    _buildSectionHeader("Dark & Dramatic Themes", themeProvider.currentMode),
                    const SizedBox(height: 12),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.neon,
                      "Neon Nights",
                      Icons.lightbulb_outline,
                      AppTheme.neon,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.aurora,
                      "Aurora Borealis",
                      Icons.blur_on,
                      AppTheme.aurora,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.crimson,
                      "Crimson Cyberpunk",
                      Icons.flash_on,
                      AppTheme.crimson,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.cosmic,
                      "Cosmic Void",
                      Icons.auto_awesome,
                      AppTheme.cosmic,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.obsidian,
                      "Obsidian Gold",
                      Icons.diamond,
                      AppTheme.obsidian,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.carbon,
                      "Carbon Fiber",
                      Icons.grid_4x4,
                      AppTheme.carbon,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.chocolate,
                      "Chocolate Luxe",
                      Icons.cookie,
                      AppTheme.chocolate,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.slate,
                      "Slate Rose",
                      Icons.layers,
                      AppTheme.slate,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.jetBlack,
                      "Jet Black Gold",
                      Icons.stars,
                      AppTheme.jetBlack,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.voidPurple,
                      "Void Purple",
                      Icons.dark_mode,
                      AppTheme.voidPurple,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.matrix,
                      "Matrix Code",
                      Icons.code,
                      AppTheme.matrix,
                    ),
                    const SizedBox(height: 10),
                    _buildCompactThemeOption(
                      context,
                      AppThemeMode.phantom,
                      "Phantom Stealth",
                      Icons.visibility_off,
                      AppTheme.phantom,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, AppThemeMode currentMode) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _isLightTheme(currentMode) ? Colors.black54 : Colors.white60,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildCompactThemeOption(
      BuildContext context,
      AppThemeMode mode,
      String title,
      IconData icon,
      AppTheme previewTheme,
      ) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isSelected = themeProvider.currentMode == mode;
        final isLightPreview = _isLightTheme(mode);

        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            themeProvider.setTheme(mode);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: previewTheme.cardGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
                if (isSelected)
                  BoxShadow(
                    color: previewTheme.accentColor.withOpacity(0.4),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
              ],
              border: Border.all(
                color: isSelected ? previewTheme.accentColor : Colors.transparent,
                width: isSelected ? 2 : 0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: previewTheme.accentGradient,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: isLightPreview ? Colors.black87 : Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                AnimatedScale(
                  scale: isSelected ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: previewTheme.accentGradient,
                      ),
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openNotificationSettings() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = themeProvider.currentTheme;

          return Container(
            decoration: BoxDecoration(
              gradient: themeProvider.backgroundGradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              top: 20,
              left: 20,
              right: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: _isLightTheme(themeProvider.currentMode)
                        ? Colors.black26
                        : Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                ShaderMask(
                  shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
                  child: Text(
                    "Notification Settings",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Control which notifications you receive",
                  style: GoogleFonts.poppins(
                    color: theme.secondaryText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                _buildNotificationToggle(
                  icon: Icons.shopping_cart_outlined,
                  title: "Cart Notifications",
                  description: "Get notified when items are added to cart",
                  value: _cartNotifications,
                  onChanged: (value) {
                    setModalState(() => _cartNotifications = value);
                    setState(() => _cartNotifications = value);
                    _saveNotificationPreferences();
                  },
                ),
                const SizedBox(height: 16),
                _buildNotificationToggle(
                  icon: Icons.favorite_outline,
                  title: "Favorite Notifications",
                  description: "Get notified when items are added to favorites",
                  value: _favoriteNotifications,
                  onChanged: (value) {
                    setModalState(() => _favoriteNotifications = value);
                    setState(() => _favoriteNotifications = value);
                    _saveNotificationPreferences();
                  },
                ),
                const SizedBox(height: 16),
                _buildNotificationToggle(
                  icon: Icons.local_shipping_outlined,
                  title: "Order Notifications",
                  description: "Get notified about order updates",
                  value: _orderNotifications,
                  onChanged: (value) {
                    setModalState(() => _orderNotifications = value);
                    setState(() => _orderNotifications = value);
                    _saveNotificationPreferences();
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: themeProvider.buttonGradient,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: Text(
                          "Done",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationToggle({
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required Function(bool) onChanged,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = themeProvider.currentTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: themeProvider.cardGradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: themeProvider.accentGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: theme.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    color: theme.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: theme.accentColor,
            inactiveThumbColor: theme.secondaryText,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return Container(
      decoration: BoxDecoration(
        gradient: themeProvider.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: theme.primaryText,
              size: 22,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: ShaderMask(
            shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
            child: Text(
              "Settings",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: Colors.white,
              ),
            ),
          ),
        ),
        body: _isLoading
            ? Center(
          child: CircularProgressIndicator(color: theme.accentColor),
        )
            : ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSectionTitle("Appearance"),
            const SizedBox(height: 10),
            _buildSettingOption(
              icon: Icons.palette_outlined,
              title: "Theme",
              subtitle: theme.name,
              onTap: () {
                HapticFeedback.selectionClick();
                _openThemeSettings();
              },
            ),
            const SizedBox(height: 25),
            _buildSectionTitle("Account"),
            const SizedBox(height: 10),
            _buildSettingOption(
              icon: Icons.lock_outline,
              title: "Change Password",
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChangePasswordScreen(),
                  ),
                );
              },
            ),
            _buildSettingOption(
              icon: Icons.notifications_outlined,
              title: "Notification Settings",
              subtitle: "Manage your notification preferences",
              onTap: () {
                HapticFeedback.selectionClick();
                _openNotificationSettings();
              },
            ),
            _buildSettingOption(
              icon: Icons.delete_outline,
              title: "Delete Account",
              subtitle: "Permanently delete your account and data",
              titleColor: theme.secondaryText,
              onTap: () {
                HapticFeedback.heavyImpact();
                _deleteAccount(context);
              },
            ),
            const SizedBox(height: 25),
            _buildSectionTitle("About"),
            const SizedBox(height: 10),
            _buildSettingOption(
              icon: Icons.info_outline,
              title: "About App",
              subtitle: "Version 1.0",
              onTap: () {
                HapticFeedback.selectionClick();
                _showSnack(context, "BuyFly Shop v1.0 — All rights reserved.");
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return ShaderMask(
      shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSettingOption({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: themeProvider.cardGradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: titleColor ?? theme.iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: titleColor ?? theme.primaryText,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: theme.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                color: theme.secondaryText.withOpacity(0.5), size: 18),
          ],
        ),
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.black87,
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
    );
  }
}