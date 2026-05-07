import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import 'product_detail_screen.dart';
import 'package:buyfly_app/core/theme/theme_provider.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final userId = FirebaseAuth.instance.currentUser!.uid;
  late final CollectionReference favoritesCollection;

  @override
  void initState() {
    super.initState();
    favoritesCollection = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites');
  }

  Future<void> _removeFavorite(String productId, String name) async {
    await favoritesCollection.doc(productId).delete();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.black87,
        content: Text(
          "$name removed from favorites 💔",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
    );
  }

  // 🔹 Fetch the real rating from /products based on product name
  Future<double> _fetchProductRating(String name) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('products')
        .where('name', isEqualTo: name)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final productData = querySnapshot.docs.first.data();
      if (productData.containsKey('rating')) {
        return (productData['rating'] as num).toDouble();
      }
    }
    return 4.5; // fallback
  }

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
              "Favorites ❤️",
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: favoritesCollection
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                  child: CircularProgressIndicator(color: theme.accentColor));
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyState();
            }

            final favorites = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final favDoc = favorites[index];
                final data = favDoc.data()! as Map<String, dynamic>;
                final name = data['name'] ?? 'Product';
                final priceValue = data['price'];
                final price = priceValue is num
                    ? priceValue.toDouble()
                    : double.tryParse(priceValue?.toString() ?? '0') ?? 0.0;

                return FutureBuilder<double>(
                  future: _fetchProductRating(name),
                  builder: (context, ratingSnapshot) {
                    final rating = ratingSnapshot.data ?? 4.5;

                    return Dismissible(
                      key: ValueKey(favDoc.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: [
                              Colors.redAccent,
                              theme.accentColor.withOpacity(0.7)
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Swipe to delete",
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.delete_outline,
                                color: Colors.white70, size: 20),
                          ],
                        ),
                      ),
                      onDismissed: (_) => _removeFavorite(favDoc.id, name),
                      child: _buildFavoriteCard(data, price, rating),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (bounds) =>
                themeProvider.accentGradient.createShader(bounds),
            child: const Icon(Icons.favorite_border,
                size: 110, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            "No favorites yet",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: theme.primaryText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Start adding products you love 💜",
            style: GoogleFonts.poppins(
              color: theme.secondaryText,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteCard(
      Map<String, dynamic> fav, double price, double rating) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(
              productName: fav['name'] ?? 'Product',
              productImage: fav['image'] ?? '',
              productPrice: price,
              productDescription: fav['description'] ?? '',
            ),
          ),
        );
        if (!mounted) return;
        setState(() {});
      },
      child: Container(
        height: 150,
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: themeProvider.cardGradient,
          boxShadow: [
            BoxShadow(
              color: theme.accentColor.withOpacity(0.2),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🖼️ Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  fav['image'] ?? '',
                  width: 75,
                  height: 75,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 75,
                      height: 75,
                      color: Colors.grey[800],
                      child: Icon(Icons.image_not_supported,
                          color: theme.iconColor),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // 🏷️ Product Info + ⭐ Rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fav['name'] ?? 'Product',
                      style: GoogleFonts.poppins(
                        color: theme.primaryText,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Rs. ${price.toStringAsFixed(0)}",
                      style: GoogleFonts.poppins(
                        color: theme.accentColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ⭐ Rating + Numeric Value
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: rating,
                          itemBuilder: (context, _) => Icon(
                            Icons.star,
                            color: theme.accentColor,
                          ),
                          itemCount: 5,
                          itemSize: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          rating.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            color: theme.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 📋 "Swipe to delete" label
              const PositionedText(),
            ],
          ),
        ),
      ),
    );
  }
}

class PositionedText extends StatelessWidget {
  const PositionedText({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.only(top: 70, right: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Swipe to delete",
              style: TextStyle(
                color: theme.secondaryText,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.delete_outline, color: theme.iconColor, size: 16),
          ],
        ),
      ),
    );
  }
}