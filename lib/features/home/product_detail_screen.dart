// product_detail_screen.dart - WITH THEME SUPPORT
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:buyfly_app/services/notification_service.dart';

import '/core/theme/theme_provider.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productName;
  final String productImage;
  final double productPrice;
  final String productDescription;

  const ProductDetailScreen({
    super.key,
    required this.productName,
    required this.productImage,
    required this.productPrice,
    required this.productDescription,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool isFavorite = false;
  String? _productDocId;
  final user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _showAllReviews = false;

  int _selectedColorIndex = 0;
  List<Map<String, dynamic>> _colors = [];
  List<String> _currentImages = [];
  final PageController _imagePageController = PageController();
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
    _resolveProductDoc();
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  Future<void> _resolveProductDoc() async {
    try {
      final q = await _firestore
          .collection('products')
          .where('name', isEqualTo: widget.productName)
          .limit(1)
          .get();
      if (q.docs.isNotEmpty) {
        setState(() {
          _productDocId = q.docs.first.id;
          final data = q.docs.first.data();

          if (data['colors'] != null && data['colors'] is List) {
            _colors = (data['colors'] as List)
                .map((e) => e as Map<String, dynamic>)
                .toList();

            if (_colors.isNotEmpty && _colors[0]['images'] != null) {
              _currentImages = (_colors[0]['images'] as List)
                  .map((e) => e.toString())
                  .toList();
            }
          } else {
            _colors = [];
            _currentImages = [];
          }
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error resolving product doc: $e");
    }
  }

  void _onColorSelected(int index) {
    setState(() {
      _selectedColorIndex = index;
      _currentImageIndex = 0;
      _imagePageController.jumpToPage(0);

      if (_colors[index]['images'] != null) {
        _currentImages = (_colors[index]['images'] as List)
            .map((e) => e.toString())
            .toList();
      }
    });
  }

  Future<void> _checkIfFavorite() async {
    if (user == null) return;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(user!.uid)
          .collection('favorites')
          .doc(widget.productName)
          .get();
      if (doc.exists) setState(() => isFavorite = true);
    } catch (e) {
      if (kDebugMode) debugPrint("fav check error: $e");
    }
  }

  Future<void> _toggleFavorite() async {
    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Please log in first.")));
      return;
    }

    final selectedColor = _colors.isNotEmpty ? _colors[_selectedColorIndex] : null;
    final currentImage = _currentImages.isNotEmpty ? _currentImages[0] : widget.productImage;

    final favRef = _firestore
        .collection('users')
        .doc(user!.uid)
        .collection('favorites')
        .doc(widget.productName);

    if (isFavorite) {
      await favRef.delete();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.black87,
          content: Text("${widget.productName} removed from favorites 💔",
              style: GoogleFonts.poppins(color: Colors.white))));
    } else {
      await favRef.set({
        'name': widget.productName,
        'image': currentImage,
        'price': widget.productPrice,
        'description': widget.productDescription,
        'selectedColor': selectedColor?['name'] ?? '',
        'colorCode': selectedColor?['code'] ?? '',
        'timestamp': FieldValue.serverTimestamp(),
      });

      await NotificationService.addNotification(
        type: 'favorite',
        message: '${widget.productName} (${selectedColor?['name'] ?? 'Default'}) added to your favorites ❤️',
        productId: _productDocId,
        productName: widget.productName,
        imageUrl: currentImage,
        targetScreen: 'favorites',
      );

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.black87,
          content: Text("${widget.productName} added to favorites ❤️",
              style: GoogleFonts.poppins(color: Colors.white))));
    }

    setState(() => isFavorite = !isFavorite);
  }

  Future<void> _addToCart() async {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please log in first.")));
      return;
    }

    final selectedColor = _colors.isNotEmpty ? _colors[_selectedColorIndex] : null;
    final currentImage = _currentImages.isNotEmpty ? _currentImages[0] : widget.productImage;

    final docId = selectedColor != null
        ? '${widget.productName}_${selectedColor['name']}'
        : widget.productName;

    final cartRef = _firestore
        .collection('users')
        .doc(user!.uid)
        .collection('cart')
        .doc(docId);

    final existingDoc = await cartRef.get();

    if (existingDoc.exists) {
      final currentQty = existingDoc.data()?['quantity'] ?? 1;
      await cartRef.update({
        'quantity': currentQty + 1,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } else {
      await cartRef.set({
        'name': widget.productName,
        'image': currentImage,
        'price': widget.productPrice,
        'description': widget.productDescription,
        'quantity': 1,
        'selectedColor': selectedColor?['name'] ?? '',
        'colorCode': selectedColor?['code'] ?? '',
        'timestamp': FieldValue.serverTimestamp(),
      });
      await NotificationService.addNotification(
        type: 'cart',
        message: "${widget.productName}${selectedColor != null ? ' (${selectedColor['name']})' : ''} added to cart 🛒",
        productId: _productDocId,
        productName: widget.productName,
        imageUrl: currentImage,
        targetScreen: 'cart',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.black87,
        content: Text(
            "${widget.productName}${selectedColor != null ? ' (${selectedColor['name']})' : ''} added to cart 🛒",
            style: GoogleFonts.poppins(color: Colors.white)
        )));
  }

  Widget _infoCard({required String title, required String content, required ThemeProvider themeProvider}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: themeProvider.cardDecoration(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: GoogleFonts.poppins(
                color: themeProvider.currentTheme.primaryText,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(content,
            style: GoogleFonts.poppins(
                color: themeProvider.currentTheme.secondaryText,
                fontSize: 14.5,
                height: 1.6)),
      ]),
    );
  }

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '';
    final d = ts.toDate();
    return "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  Future<String?> _fetchUserPhoto(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data()!;
        // check several common keys (profileImage is first - Cloudinary uploads should write here)
        final candidateKeys = [
          'profileImage', // preferred (Cloudinary profile image)
          'profilePic',
          'photoURL',     // common
          'photo',
          'avatar'
        ];

        for (final k in candidateKeys) {
          final val = (data[k] ?? '').toString().trim();
          if (val.isNotEmpty) return val;
        }
      }

      // Fallback: if the requested userId is the currently signed-in user, try FirebaseAuth.photoURL
      final current = FirebaseAuth.instance.currentUser;
      if (current != null && current.uid == userId) {
        final pu = current.photoURL;
        if (pu != null && pu.isNotEmpty) return pu;
      }
    } catch (e) {
      if (kDebugMode) debugPrint("fetch user photo error: $e");
    }
    return null;
  }


  Future<void> _openImageGallery(List<String> images, int initialIndex, ThemeProvider themeProvider) async {
    if (images.isEmpty) return;
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          child: _ImageGallery(images: images, initialIndex: initialIndex, themeProvider: themeProvider),
        );
      },
    );
  }

  Widget _buildImageCarousel(ThemeProvider themeProvider) {
    final images = _currentImages.isNotEmpty ? _currentImages : [widget.productImage];

    return Column(
      children: [
        Container(
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: themeProvider.currentTheme.accentColor.withOpacity(0.4),
                blurRadius: 30,
                offset: const Offset(0, 20),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: PageView.builder(
              controller: _imagePageController,
              itemCount: images.length,
              onPageChanged: (index) {
                setState(() => _currentImageIndex = index);
              },
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _openImageGallery(images, index, themeProvider),
                  child: Image.network(
                    images[index],
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: Colors.white10),
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 12),

        if (images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
                  (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentImageIndex == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentImageIndex == index
                      ? themeProvider.currentTheme.accentColor
                      : Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),

        const SizedBox(height: 8),

        if (images.length > 1)
          Text(
            "${_currentImageIndex + 1} / ${images.length}",
            style: GoogleFonts.poppins(
              color: themeProvider.currentTheme.secondaryText,
              fontSize: 13,
            ),
          ),
      ],
    );
  }

  Widget _buildColorSelector(ThemeProvider themeProvider) {
    if (_colors.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: themeProvider.cardGradient,
        border: Border.all(
          color: themeProvider.currentTheme.accentColor.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: themeProvider.currentTheme.accentColor.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: themeProvider.accentGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.palette_outlined,
                  color: themeProvider.currentTheme.primaryText,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Available Colors",
                style: GoogleFonts.poppins(
                  color: themeProvider.currentTheme.primaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: themeProvider.currentTheme.accentColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _parseColor(_colors[_selectedColorIndex]['code'] ?? '#000000'),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: _parseColor(_colors[_selectedColorIndex]['code'] ?? '#000000')
                            .withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Selected",
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _colors[_selectedColorIndex]['name'] ?? '',
                        style: GoogleFonts.poppins(
                          color: themeProvider.currentTheme.accentColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: themeProvider.accentGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "ACTIVE",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(_colors.length, (index) {
              final color = _colors[index];
              final colorCode = color['code'] ?? '#000000';
              final colorName = color['name'] ?? '';
              final isSelected = index == _selectedColorIndex;

              return GestureDetector(
                onTap: () => _onColorSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: isSelected ? themeProvider.accentGradient : null,
                          border: !isSelected
                              ? Border.all(color: Colors.white12, width: 2)
                              : null,
                          boxShadow: isSelected
                              ? [
                            BoxShadow(
                              color: themeProvider.currentTheme.accentColor.withOpacity(0.6),
                              blurRadius: 16,
                              spreadRadius: 2,
                            )
                          ]
                              : null,
                        ),
                        padding: const EdgeInsets.all(3),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _parseColor(colorCode),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withOpacity(0.3),
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 24,
                            ),
                          )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 56,
                        child: Text(
                          colorName,
                          style: GoogleFonts.poppins(
                            color: isSelected
                                ? themeProvider.currentTheme.accentColor
                                : Colors.white54,
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String colorCode) {
    try {
      String code = colorCode.trim().toLowerCase();

      if (code.startsWith('#')) {
        return Color(int.parse(code.replaceFirst('#', '0xFF')));
      }

      if (code.startsWith('0x')) {
        return Color(int.parse(code));
      }

      final colorMap = {
        'red': const Color(0xFFFF0000),
        'darkred': const Color(0xFF8B0000),
        'blue': const Color(0xFF0000FF),
        'darkblue': const Color(0xFF00008B),
        'green': const Color(0xFF00FF00),
        'yellow': const Color(0xFFFFFF00),
        'gold': const Color(0xFFFFD700),
        'purple': const Color(0xFF800080),
        'black': const Color(0xFF000000),
        'white': const Color(0xFFFFFFFF),
        'gray': const Color(0xFF808080),
        'grey': const Color(0xFF808080),
        'orange': const Color(0xFFFFA500),
        'pink': const Color(0xFFFFC0CB),
        'brown': const Color(0xFFA52A2A),
        'cyan': const Color(0xFF00FFFF),
      };

      String normalizedCode = code.replaceAll(' ', '').replaceAll('-', '');

      if (colorMap.containsKey(normalizedCode)) {
        return colorMap[normalizedCode]!;
      }

      if (colorMap.containsKey(code)) {
        return colorMap[code]!;
      }

      return const Color(0xFF808080);

    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error parsing color $colorCode: $e");
      }
      return const Color(0xFF808080);
    }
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
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded,
                color: themeProvider.currentTheme.iconColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: ShaderMask(
            shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
            child: Text(
              "Product Details",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? const Color(0xFFFF1493) : themeProvider.currentTheme.iconColor,
              ),
              onPressed: _toggleFavorite,
            )
          ],
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildImageCarousel(themeProvider),

                  const SizedBox(height: 18),

                  ShaderMask(
                    shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
                    child: Text(
                      widget.productName,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 10),

                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: _productDocId != null
                        ? _firestore.collection('products').doc(_productDocId).snapshots()
                        : null,
                    builder: (context, prodSnap) {
                      double rating = 0.0;
                      int sold = 0;
                      int ratingCount = 0;
                      if (prodSnap.hasData && prodSnap.data!.exists) {
                        final data = prodSnap.data!.data()!;
                        final ratingValue = data['rating'] ?? 0;
                        rating = (ratingValue is int)
                            ? ratingValue.toDouble()
                            : (ratingValue as num).toDouble();

                        final soldValue = data['sold'] ?? 0;
                        sold = (soldValue is int)
                            ? soldValue
                            : (soldValue as num).toInt();

                        final ratingCountValue = data['ratingCount'] ?? 0;
                        ratingCount = (ratingCountValue is int)
                            ? ratingCountValue
                            : (ratingCountValue as num).toInt();
                      }
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RatingBarIndicator(
                                rating: rating,
                                itemBuilder: (context, _) =>
                                    Icon(Icons.star, color: themeProvider.currentTheme.accentColor),
                                itemCount: 5,
                                itemSize: 22,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                rating.toStringAsFixed(1),
                                style: GoogleFonts.poppins(
                                  color: themeProvider.currentTheme.accentColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                "• $sold sold",
                                style: GoogleFonts.poppins(
                                  color: themeProvider.currentTheme.secondaryText,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (ratingCount > 0)
                                Text(
                                  "($ratingCount)",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),

                  Text(
                    "Rs. ${widget.productPrice.toStringAsFixed(0)}",
                    style: GoogleFonts.poppins(
                      color: themeProvider.currentTheme.accentColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  _buildColorSelector(themeProvider),

                  const SizedBox(height: 8),

                  _infoCard(
                    title: "Product Description",
                    content: widget.productDescription,
                    themeProvider: themeProvider,
                  ),
                  _infoCard(
                    title: "Specifications",
                    content:
                    "• Premium build material\n•  Warranty: 7 Days\n• Available in multiple colors",
                    themeProvider: themeProvider,
                  ),
                  _infoCard(
                    title: "Offers",
                    content:
                    "🎁 Buy 3 & Get 10% Off\n🚚 Free shipping over Rs. 2000\n🔁 Easy 7-Day Return Policy",
                    themeProvider: themeProvider,
                  ),

                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.reviews, color: themeProvider.currentTheme.accentColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Customer reviews",
                            style: GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText),
                          ),
                        ),
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                          stream: _productDocId != null
                              ? _firestore
                              .collection('products')
                              .doc(_productDocId)
                              .snapshots()
                              : null,
                          builder: (ctx, snap) {
                            final count = (snap.hasData && snap.data!.exists)
                                ? (snap.data!.data()?['ratingCount'] ?? 0)
                                : 0;
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "$count",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white54,
                                    fontSize: 13,
                                  ),
                                ),
                                if (count > 2) ...[
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () => setState(
                                            () => _showAllReviews = !_showAllReviews),
                                    child: Text(
                                      _showAllReviews ? "See less" : "See all",
                                      style: GoogleFonts.poppins(
                                        color: themeProvider.currentTheme.accentColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (_productDocId == null)
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        "No product record found in database.",
                        style: GoogleFonts.poppins(color: Colors.white54),
                      ),
                    )
                  else
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _firestore
                          .collection('products')
                          .doc(_productDocId)
                          .collection('reviews')
                          .orderBy('createdAt', descending: true)
                          .snapshots(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final docs = snap.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Text(
                              "No reviews yet.",
                              style: GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText),
                            ),
                          );
                        }

                        final toShow = _showAllReviews ? docs : docs.take(2).toList();

                        return Column(
                          children: [
                            ...toShow.map((d) {
                              final m = d.data();
                              final userName = (m['userName'] ?? 'User').toString();
                              final ratingValue = m['rating'] ?? 0;
                              final numericRating = (ratingValue is int)
                                  ? ratingValue
                                  : (ratingValue as num).toInt();
                              final text = (m['text'] ?? '').toString();
                              final images = (m['images'] as List<dynamic>?)
                                  ?.cast<String>() ??
                                  [];
                              final createdAt = m['createdAt'] as Timestamp?;
                              final userId = (m['userId'] ?? '').toString();

                              return FutureBuilder<String?>(
                                future: _fetchUserPhoto(userId),
                                builder: (context, photoSnap) {
                                  final photoUrl = photoSnap.data;
                                  return GestureDetector(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => ReviewDetailDialog(
                                          userName: userName,
                                          userPhotoUrl: photoUrl,
                                          rating: numericRating,
                                          text: text,
                                          images: images,
                                          createdAt: createdAt,
                                          onImageTap: (idx) =>
                                              _openImageGallery(images, idx, themeProvider),
                                          themeProvider: themeProvider,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: themeProvider.cardDecoration(radius: 12),
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 20,
                                                backgroundColor: Colors.white10,
                                                backgroundImage: (photoUrl != null &&
                                                    photoUrl.isNotEmpty)
                                                    ? NetworkImage(photoUrl)
                                                as ImageProvider
                                                    : null,
                                                child: (photoUrl == null ||
                                                    photoUrl.isEmpty)
                                                    ? Text(
                                                    userName.isNotEmpty
                                                        ? userName[0]
                                                        .toUpperCase()
                                                        : 'U',
                                                    style: GoogleFonts.poppins(
                                                        color: Colors.white))
                                                    : null,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  userName,
                                                  style: GoogleFonts.poppins(
                                                    color: themeProvider.currentTheme.primaryText,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  Icon(Icons.star,
                                                      color: themeProvider.currentTheme.accentColor, size: 16),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    numericRating.toString(),
                                                    style: GoogleFonts.poppins(
                                                        color: themeProvider.currentTheme.secondaryText),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          if (text.isNotEmpty)
                                            Text(
                                              text.length > 160 && !_showAllReviews
                                                  ? "${text.substring(0, min(160, text.length))}…"
                                                  : text,
                                              style: GoogleFonts.poppins(
                                                  color: themeProvider.currentTheme.secondaryText),
                                            ),
                                          if (images.isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            SizedBox(
                                              height: 72,
                                              child: ListView.builder(
                                                scrollDirection: Axis.horizontal,
                                                itemCount: min(images.length, 3),
                                                itemBuilder: (ctx, idx) {
                                                  final src = images[idx];
                                                  final isLast = idx == 2 &&
                                                      images.length > 3;
                                                  return Padding(
                                                    padding: const EdgeInsets.only(
                                                        right: 8),
                                                    child: GestureDetector(
                                                      onTap: () =>
                                                          _openImageGallery(
                                                              images, idx, themeProvider),
                                                      child: Stack(
                                                        children: [
                                                          ClipRRect(
                                                            borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                            child: Image.network(
                                                              src,
                                                              width: 72,
                                                              height: 72,
                                                              fit: BoxFit.cover,
                                                              errorBuilder: (_,
                                                                  __, ___) =>
                                                                  Container(
                                                                      width: 72,
                                                                      height: 72,
                                                                      color: Colors
                                                                          .white10),
                                                            ),
                                                          ),
                                                          if (isLast)
                                                            Container(
                                                              width: 72,
                                                              height: 72,
                                                              decoration:
                                                              BoxDecoration(
                                                                color: Colors
                                                                    .black45,
                                                                borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                    8),
                                                              ),
                                                              child: Center(
                                                                child: Text(
                                                                  "+${images.length - 2}",
                                                                  style: GoogleFonts
                                                                      .poppins(
                                                                    color: Colors
                                                                        .white,
                                                                    fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 8),
                                          Text(
                                            _formatDate(createdAt),
                                            style: GoogleFonts.poppins(
                                              color: Colors.white54,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                            const SizedBox(height: 8),
                          ],
                        );
                      },
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),

            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: themeProvider.currentTheme.cardGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.42,
                      child: _gradientButton(
                        icon: Icons.shopping_cart_outlined,
                        label: "Add to Cart",
                        height: 46,
                        gradient: themeProvider.currentTheme.buttonGradient,
                        onTap: _addToCart,
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.42,
                      child: _gradientButton(
                        icon: Icons.shopping_bag_rounded,
                        label: "Buy Now",
                        height: 46,
                        gradient: themeProvider.currentTheme.accentGradient,
                        onTap: () {
                          final double parsedPrice = widget.productPrice;
                          final selectedColor = _colors.isNotEmpty
                              ? _colors[_selectedColorIndex]
                              : null;
                          final currentImage = _currentImages.isNotEmpty
                              ? _currentImages[0]
                              : widget.productImage;
                          final selectedItems = [
                            {
                              'name': widget.productName,
                              'price': parsedPrice,
                              'image': currentImage,
                              'quantity': 1,
                              'selectedColor': selectedColor?['name'] ?? '',
                              'colorCode': selectedColor?['code'] ?? '',
                            }
                          ];
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CheckoutScreen(
                                selectedItems: selectedItems,
                                totalPrice: parsedPrice,
                              ),
                            ),
                          );
                        },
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
  }

  Widget _gradientButton({
    required String label,
    required List<Color> gradient,
    required VoidCallback onTap,
    IconData? icon,
    double height = 50,
  }) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
        onPressed: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Container(
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageGallery extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final ThemeProvider themeProvider;

  const _ImageGallery({
    required this.images,
    required this.initialIndex,
    required this.themeProvider,
  });

  @override
  State<_ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<_ImageGallery> {
  late PageController _pc;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _pc = PageController(initialPage: widget.initialIndex);
    _page = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final maxH = MediaQuery.of(context).size.height * 0.85;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: BoxDecoration(
        gradient: widget.themeProvider.cardGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.close, color: widget.themeProvider.currentTheme.iconColor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "${_page + 1} / ${images.length}",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(color: widget.themeProvider.currentTheme.secondaryText),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: images.length,
              onPageChanged: (p) => setState(() => _page = p),
              itemBuilder: (ctx, idx) {
                final src = images[idx];
                return Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: Image.network(
                        src,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) =>
                            Container(color: Colors.white10),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (images.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  images.length,
                      (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 12 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i
                          ? widget.themeProvider.currentTheme.accentColor
                          : Colors.white24,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ReviewDetailDialog extends StatelessWidget {
  final String userName;
  final String? userPhotoUrl;
  final int rating;
  final String text;
  final List<String> images;
  final Timestamp? createdAt;
  final void Function(int index)? onImageTap;
  final ThemeProvider themeProvider;

  const ReviewDetailDialog({
    super.key,
    required this.userName,
    required this.userPhotoUrl,
    required this.rating,
    required this.text,
    required this.images,
    required this.createdAt,
    this.onImageTap,
    required this.themeProvider,
  });

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final imagesHeight = images.isNotEmpty ? min(screenH * 0.42, 360.0) : 0.0;
    final textHeight = (text.isNotEmpty) ? min(screenH * 0.3, 360.0) : 0.0;
    final totalPref = 120 + imagesHeight + textHeight;
    final maxH = min(totalPref, screenH * 0.85);

    return Dialog(
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        constraints: BoxConstraints(maxWidth: 720, maxHeight: maxH),
        decoration: BoxDecoration(
          gradient: themeProvider.cardGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: (userPhotoUrl != null &&
                      userPhotoUrl!.isNotEmpty)
                      ? NetworkImage(userPhotoUrl!) as ImageProvider
                      : null,
                  child: (userPhotoUrl == null || userPhotoUrl!.isEmpty)
                      ? Text(userName.isNotEmpty
                      ? userName[0].toUpperCase()
                      : 'U')
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: GoogleFonts.poppins(
                          color: themeProvider.currentTheme.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          RatingBarIndicator(
                            rating: rating.toDouble(),
                            itemBuilder: (_, __) => Icon(Icons.star,
                                color: themeProvider.currentTheme.accentColor),
                            itemCount: 5,
                            itemSize: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            rating.toString(),
                            style:
                            GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                Text(
                  _formatDate(createdAt),
                  style: GoogleFonts.poppins(color: Colors.white54),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (text.isNotEmpty)
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    text,
                    style: GoogleFonts.poppins(
                      color: themeProvider.currentTheme.secondaryText,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            if (images.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: imagesHeight,
                child: PageView.builder(
                  itemCount: images.length,
                  itemBuilder: (ctx, idx) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        showDialog(
                          context: ctx,
                          builder: (_) {
                            return Dialog(
                              backgroundColor: Colors.transparent,
                              insetPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 24),
                              child: _ImageGallery(
                                images: images,
                                initialIndex: idx,
                                themeProvider: themeProvider,
                              ),
                            );
                          },
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          images[idx],
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              Container(color: Colors.white10),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.currentTheme.accentColor,
                ),
                child: Text("Close", style: GoogleFonts.poppins(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '';
    final d = ts.toDate();
    return "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }
}