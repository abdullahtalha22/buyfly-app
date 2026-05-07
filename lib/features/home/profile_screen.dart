// profile_screen.dart - WITH THEME SUPPORT
import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:provider/provider.dart';

import '/core/theme/theme_provider.dart';
import 'settings_screen.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {

  final User? user = FirebaseAuth.instance.currentUser;

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isEditing = false;
  bool _loading = true;
  bool _uploadingImage = false;
  String? _profileImageUrl;

  late AnimationController _animController;
  late Animation<double> _iconRotation;
  late AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _iconRotation = Tween<double>(begin: 0, end: 2 * pi)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeInOut));

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _nameController.text = user?.displayName ?? '';
    _profileImageUrl = user?.photoURL;
    _loadProfileFromFirestore();
  }

  @override
  void dispose() {
    _animController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileFromFirestore() async {
    if (user == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _addressController.text = data['address'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        if (_nameController.text.isEmpty) _nameController.text = data['name'] ?? '';
        if (data['profileImage'] != null && data['profileImage'].toString().isNotEmpty) {
          _profileImageUrl = data['profileImage'];
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile == null) return;

    setState(() => _uploadingImage = true);

    try {
      // 🟣 Replace with your own Cloudinary details
      const cloudName = 'drejyszit';
      const uploadPreset = 'buyfly_unsigned';

      final uploadUrl = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

      final uploadRequest = http.MultipartRequest('POST', uploadUrl)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', pickedFile.path));

      final response = await uploadRequest.send();
      final resBody = await http.Response.fromStream(response);
      final data = jsonDecode(resBody.body);

      if (response.statusCode != 200) {
        throw Exception('Upload failed: ${data['error']['message']}');
      }

      final imageUrl = data['secure_url'];

      // 🟡 Save to Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .set({'profileImage': imageUrl}, SetOptions(merge: true));

      // 🟢 Update Firebase Auth photoURL too
      await user!.updatePhotoURL(imageUrl);
      setState(() => _profileImageUrl = imageUrl);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile image updated ✅',
                style: GoogleFonts.poppins(color: Colors.white)),
            backgroundColor: Colors.black87,
          ),
        );
      }
    } catch (e) {
      debugPrint('Cloudinary upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e',
                style: GoogleFonts.poppins(color: Colors.white)),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }


  Future<void> _saveProfile() async {
    if (user == null) return;
    final name = _nameController.text.trim();
    final address = _addressController.text.trim();
    final phone = _phoneController.text.trim();

    try {
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
        'name': name,
        'address': address,
        'phone': phone,
        'email': user!.email,
        'profileImage': _profileImageUrl ?? '',
      }, SetOptions(merge: true));

      if ((user!.displayName ?? '') != name) {
        await user!.updateDisplayName(name);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile saved successfully ✅',
              style: GoogleFonts.poppins(color: Colors.white)),
          backgroundColor: Colors.black87,
        ),
      );
    } catch (_) {}
  }

  Future<void> _logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      final googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.disconnect();
        await googleSignIn.signOut();
      }
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Container(
      decoration: themeProvider.backgroundDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: ShaderMask(
            shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
            child: Text(
              "Your Profile",
              style: GoogleFonts.poppins(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(FluentIcons.settings_24_regular,
                  color: themeProvider.currentTheme.iconColor),
              onPressed: () {
                Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              },
            ),
          ],
        ),
        body: _loading
            ? Center(child: CircularProgressIndicator(color: themeProvider.currentTheme.accentColor))
            : Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _buildProfileCard(themeProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(ThemeProvider themeProvider) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 70),
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 40),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: themeProvider.cardGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: themeProvider.currentTheme.accentColor.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 4,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text(user?.email ?? "guest@example.com",
                  style: GoogleFonts.poppins(
                      color: themeProvider.currentTheme.secondaryText,
                      fontSize: 13)),
              const SizedBox(height: 22),
              _profileField("Full Name", _nameController,
                  icon: FluentIcons.person_24_regular,
                  enabled: _isEditing,
                  themeProvider: themeProvider),
              _profileField("Address", _addressController,
                  icon: FluentIcons.location_24_regular,
                  enabled: _isEditing,
                  multiLine: true,
                  themeProvider: themeProvider),
              _profileField("Phone Number", _phoneController,
                  icon: FluentIcons.call_24_regular,
                  enabled: _isEditing,
                  themeProvider: themeProvider),
              const SizedBox(height: 28),
              _logoutButton(themeProvider),
            ],
          ),
        ),

        // Replace the Positioned widget that contains the profile image (around line 275)
// with this updated version:

        Positioned(
          top: 20,
          child: AnimatedBuilder(
            animation: _ringController,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      themeProvider.currentTheme.accentGradient[0],
                      themeProvider.currentTheme.accentGradient.length > 1
                          ? themeProvider.currentTheme.accentGradient[1]
                          : themeProvider.currentTheme.accentGradient[0],
                      themeProvider.currentTheme.accentGradient[0],
                    ],
                    stops: const [0.0, 0.5, 1.0],
                    transform: GradientRotation(_ringController.value * 2 * pi),
                  ),
                  // Add a contrasting shadow to make the ring visible on all backgrounds
                  boxShadow: [
                    BoxShadow(
                      color: themeProvider.currentTheme.accentColor.withOpacity(0.6),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // Use background gradient to create contrast
                    gradient: themeProvider.backgroundGradient,
                    border: Border.all(
                      color: themeProvider.currentTheme.accentColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 55,
                    backgroundImage: _profileImageUrl != null && _profileImageUrl!.isNotEmpty
                        ? NetworkImage(_profileImageUrl!)
                        : const AssetImage('assets/images/user.png') as ImageProvider,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: _uploadingImage ? null : _pickProfileImage,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: themeProvider.accentGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: themeProvider.currentTheme.accentColor.withOpacity(0.5),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: _uploadingImage
                                  ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                                  : const Icon(
                                FluentIcons.camera_24_regular,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        Positioned(
          top: 50,
          right: 25,
          child: AnimatedBuilder(
            animation: _iconRotation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _iconRotation.value,
                child: GestureDetector(
                  onTap: () async {
                    if (_isEditing) await _saveProfile();
                    setState(() => _isEditing = !_isEditing);
                    _animController.forward(from: 0);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: themeProvider.accentGradient,
                      boxShadow: [
                        BoxShadow(
                          color: themeProvider.currentTheme.accentColor.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isEditing
                          ? FluentIcons.checkmark_circle_24_regular
                          : FluentIcons.edit_24_regular,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }


  Widget _profileField(String label, TextEditingController controller,
      {required bool enabled,
        required IconData icon,
        bool multiLine = false,
        required ThemeProvider themeProvider}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: themeProvider.cardGradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.7),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(-2, -2),
          ),
        ],
        border: Border.all(
          color: enabled
              ? themeProvider.currentTheme.accentColor
              : Colors.white10,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: themeProvider.currentTheme.iconColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
                  child: Text(label,
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
                TextField(
                  controller: controller,
                  enabled: enabled,
                  maxLines: multiLine ? 3 : 1,
                  style: GoogleFonts.poppins(
                      color: themeProvider.currentTheme.primaryText,
                      fontSize: 13),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _logoutButton(ThemeProvider themeProvider) {
    return GestureDetector(
      onTap: _logout,
      child: Container(
        height: 50,
        width: 170,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: themeProvider.buttonGradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: themeProvider.currentTheme.accentColor.withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(FluentIcons.sign_out_24_regular, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text("Logout",
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}