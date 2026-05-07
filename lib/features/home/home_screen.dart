// home_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:provider/provider.dart';

import 'categories_screen.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import 'subcategories_screen.dart';
import 'package:buyfly_app/features/search/search_screen.dart';
import 'package:buyfly_app/features/home/product_detail_screen.dart';
import 'notification_screen.dart';
import 'package:buyfly_app/features/home/widgets/animated_bell_icon.dart';
import 'package:buyfly_app/features/orders_screen.dart';
import 'package:buyfly_app/core/theme/theme_provider.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String? userPhoto;

  const HomeScreen({super.key, required this.userName, this.userPhoto});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String userName = '';
  String? userPhoto;
  String searchQuery = '';
  int _selectedIndex = 0;
  int _selectedCategory = 0;
  final TextEditingController _searchController = TextEditingController();

  late AnimationController _bellController;
  late Animation<double> _bellAnimation;

  final List<Map<String, dynamic>> _categoriesLocal = [
    {"icon": Icons.phone_iphone, "label": "Phones"},
    {"icon": Icons.watch, "label": "Watches"},
    {"icon": Icons.headphones, "label": "Audio"},
    {"icon": Icons.tv, "label": "TVs"},
    {"icon": Icons.chair, "label": "Furniture"},
    {"icon": Icons.laptop, "label": "Laptops"},
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserDataSafe();

    _bellController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _bellAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.12), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.12, end: 0.12), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.12, end: -0.08), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -0.08, end: 0.06), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.06, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bellController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _bellController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserDataSafe() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        userName = widget.userName;
        userPhoto = widget.userPhoto;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (!mounted) return;
      setState(() {
        userName = (doc.data()?['name'] as String?) ?? widget.userName;
        userPhoto =
            (doc.data()?['profileImage'] as String?) ?? widget.userPhoto;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        userName = widget.userName;
        userPhoto = widget.userPhoto;
      });
    }
  }

  Future<void> _navigateTo(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    _searchController.clear();
    setState(() => searchQuery = '');
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildHome();
      case 1:
        return const CategoriesScreen();
      case 2:
        return const CartScreen();
      case 3:
        return const OrdersScreen();
      case 4:
        return const ProfileScreen();
      default:
        return _buildHome();
    }
  }

  Widget _buildHome() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with avatar + animated bell
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withOpacity(0.06),
                    backgroundImage:
                    (userPhoto != null && userPhoto!.isNotEmpty)
                        ? NetworkImage(userPhoto!)
                        : const AssetImage('assets/images/avatar.png')
                    as ImageProvider,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            themeProvider.accentGradient.createShader(bounds),
                        child: Text(
                          "Hi, ${userName.isNotEmpty ? userName.split(' ')[0] : 'User'} 👋",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        "Welcome back!",
                        style: GoogleFonts.poppins(
                            color: theme.secondaryText, fontSize: 13),
                      ),
                    ],
                  ),
                ]),

                // Favorites + Notification Icons
                Row(
                  children: [
                    // Premium Favorite Icon
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: themeProvider.cardGradient,
                        boxShadow: [
                          BoxShadow(
                            color: theme.accentColor.withOpacity(0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const FavoritesScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),

                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: themeProvider.cardGradient,
                        boxShadow: [
                          BoxShadow(
                            color: theme.accentColor.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: AnimatedBellIcon(
                        bellColor: theme.accentColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Search box
            Container(
              decoration: themeProvider.cardDecoration(),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: theme.primaryText),
                textInputAction: TextInputAction.search,
                onSubmitted: (val) {
                  final query = val.trim();
                  if (query.isEmpty) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SearchScreen(initialQuery: query),
                    ),
                  ).then((_) => _searchController.clear());
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search, color: theme.iconColor),
                  hintText: "Search products...",
                  hintStyle: GoogleFonts.poppins(
                      color: theme.secondaryText, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Categories header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) =>
                      themeProvider.accentGradient.createShader(bounds),
                  child: Text("Categories",
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
                TextButton(
                  onPressed: () => _navigateTo(const CategoriesScreen()),
                  child: Text("See All",
                      style: GoogleFonts.poppins(
                          color: theme.accentColor,
                          fontWeight: FontWeight.w600)),
                )
              ],
            ),
            const SizedBox(height: 14),

            // REPLACE THE ENTIRE CATEGORIES SECTION IN home_screen.dart
// Find this section (around lines 280-320) and replace it completely

// Categories list
            SizedBox(
              height: 95,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categoriesLocal.length,
                itemBuilder: (context, index) {
                  final c = _categoriesLocal[index];
                  final label = c['label'] as String;
                  final iconData = c['icon'] as IconData;
                  final isSelected = _selectedCategory == index;

                  return GestureDetector(
                    onTap: () async {
                      setState(() => _selectedCategory = index);

                      // Fetch subcategories from Firestore
                      try {
                        final doc = await FirebaseFirestore.instance
                            .collection('categories')
                            .doc(label)
                            .get();

                        if (doc.exists && mounted) {
                          final data = doc.data() as Map<String, dynamic>;
                          final subcategories = List<String>.from(data['subcategories'] ?? []);

                          await _navigateTo(
                            SubcategoriesScreen(
                              categoryLabel: label,
                              subcategories: subcategories,
                            ),
                          );
                        } else {
                          // Fallback if category not found
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Category "$label" not found'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error loading category: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 90,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: themeProvider.accentGradient,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(iconData, color: Colors.white, size: 26),
                          const SizedBox(height: 8),
                          Text(
                            label,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            // Popular items header
            ShaderMask(
              shaderCallback: (bounds) =>
                  themeProvider.accentGradient.createShader(bounds),
              child: Text("Popular Items",
                  style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 240,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .orderBy('soldCount', descending: true)
                    .limit(6)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                        child: CircularProgressIndicator(
                            color: theme.accentColor));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('products')
                          .orderBy('rating', descending: true)
                          .limit(6)
                          .snapshots(),
                      builder: (context, ratingSnap) {
                        if (ratingSnap.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                              child: CircularProgressIndicator(
                                  color: theme.accentColor));
                        }

                        final docs = ratingSnap.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('products')
                                .limit(6)
                                .snapshots(),
                            builder: (context, randomSnap) {
                              if (!randomSnap.hasData ||
                                  randomSnap.data!.docs.isEmpty) {
                                return Center(
                                    child: Text(
                                      "No popular items available",
                                      style: GoogleFonts.poppins(
                                          color: theme.secondaryText),
                                    ));
                              }
                              return _buildProductList(randomSnap.data!.docs);
                            },
                          );
                        } else {
                          return _buildProductList(docs);
                        }
                      },
                    );
                  }

                  return _buildProductList(snapshot.data!.docs);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList(List<QueryDocumentSnapshot> docs) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        final name = data['name'] ?? 'Unnamed';
        final price = data['price']?.toString() ?? '';
        final image = data['image'] ??
            'https://via.placeholder.com/200x200.png?text=No+Image';
        final rating = (data['rating'] ?? 0).toDouble();
        final description = data['description'] ?? '';

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  productName: name,
                  productImage: image,
                  productPrice: double.tryParse(price) ?? 0.0,
                  productDescription: description,
                ),
              ),
            );
          },
          child: Container(
            width: 170,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: themeProvider.cardGradient,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
                  child: Image.network(
                    image,
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                if (rating > 4.5)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: themeProvider.accentGradient,
                        boxShadow: [
                          BoxShadow(
                            color: theme.accentColor.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            "Top Rated",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                Positioned(
                  top: 130,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: theme.primaryText,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            ...List.generate(5, (starIndex) {
                              return Icon(
                                starIndex < rating.round()
                                    ? Icons.star
                                    : Icons.star_border,
                                color: theme.accentColor,
                                size: 16,
                              );
                            }),
                            const SizedBox(width: 5),
                            Text(
                              rating.toStringAsFixed(1),
                              style: GoogleFonts.poppins(
                                color: theme.secondaryText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Rs. $price",
                          style: GoogleFonts.poppins(
                            color: theme.accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavIcon(int index, IconData icon) {
    bool isSelected = _selectedIndex == index;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    final List<List<Color>> iconGradients = [
      theme.accentGradient,
      theme.accentGradient,
      theme.buttonGradient,
      theme.accentGradient,
      theme.cardGradient,
    ];

    return Stack(
      alignment: Alignment.center,
      children: [
        if (isSelected)
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: iconGradients[index],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.accentColor.withOpacity(0.6),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        AnimatedScale(
          scale: isSelected ? 1.25 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Icon(
            icon,
            size: 30,
            color: isSelected ? Colors.white : theme.iconColor,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Container(
      decoration: themeProvider.backgroundDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: _buildBody(),
        bottomNavigationBar: CurvedNavigationBar(
          backgroundColor: Colors.transparent,
          color: themeProvider.currentTheme.cardGradient.first,
          buttonBackgroundColor: Colors.transparent,
          height: 65,
          index: _selectedIndex,
          items: [
            _buildNavIcon(0, Icons.home_filled),
            _buildNavIcon(1, Icons.category),
            _buildNavIcon(2, Icons.shopping_cart_checkout),
            _buildNavIcon(3, Icons.receipt_long),
            _buildNavIcon(4, Icons.person),
          ],
          onTap: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }
}