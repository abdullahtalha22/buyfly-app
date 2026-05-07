// category_detail_screen.dart 
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '/core/theme/theme_provider.dart';
import 'product_detail_screen.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String categoryId;
  final String subcategoryId;
  final String categoryName;
  final String subcategoryName;

  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
    required this.subcategoryId,
    required this.categoryName,
    required this.subcategoryName,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  String sortBy = "Newest First";
  double minPrice = 0;
  double maxPrice = 200000;
  double minRating = 0;

  @override
  void initState() {
    super.initState();
    _loadSavedFilters();
  }

  Future<void> _loadSavedFilters() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      sortBy = prefs.getString('sortBy') ?? "Newest First";
      minPrice = prefs.getDouble('minPrice') ?? 0;
      double savedMaxPrice = prefs.getDouble('maxPrice') ?? 200000;
      maxPrice = savedMaxPrice > 200000 ? 200000 : savedMaxPrice;
      minRating = prefs.getDouble('minRating') ?? 0;
    });
  }

  Future<void> _saveFilters() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sortBy', sortBy);
    await prefs.setDouble('minPrice', minPrice);
    await prefs.setDouble('maxPrice', maxPrice);
    await prefs.setDouble('minRating', minRating);
  }

  Query _buildQuery() {
    Query query = FirebaseFirestore.instance
        .collection('products')
        .where('category', isEqualTo: widget.categoryName)
        .where('subcategory', isEqualTo: widget.subcategoryName)
        .where('price', isGreaterThanOrEqualTo: minPrice)
        .where('price', isLessThanOrEqualTo: maxPrice)
        .where('rating', isGreaterThanOrEqualTo: minRating);

    switch (sortBy) {
      case "Price: Low to High":
        query = query.orderBy('price', descending: false);
        break;
      case "Price: High to Low":
        query = query.orderBy('price', descending: true);
        break;
      case "Top Rated":
        query = query.orderBy('rating', descending: true);
        break;
      case "Newest First":
        query = query.orderBy('timestamp', descending: true);
        break;
      case "Best Match":
        query = query.orderBy('timestamp', descending: true);
        break;
      default:
        query = query.orderBy('timestamp', descending: true);
        break;
    }

    return query;
  }

  void _openFilterSheet(ThemeProvider themeProvider) {
    final theme = themeProvider.currentTheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        double tempMinPrice = minPrice;
        double tempMaxPrice = maxPrice > 200000 ? 200000 : maxPrice;
        double tempMinRating = minRating;
        String tempSort = sortBy;

        return FractionallySizedBox(
          heightFactor: 0.55,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: themeProvider.backgroundGradient,
                ),
                child: StatefulBuilder(
                  builder: (context, setModalState) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 50,
                            height: 5,
                            decoration: BoxDecoration(
                              color: theme.iconColor.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: ShaderMask(
                            shaderCallback: (bounds) =>
                                themeProvider.accentGradient.createShader(bounds),
                            child: Text(
                              "Filters",
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Sort Section
                        Text(
                          "Sort By",
                          style: GoogleFonts.poppins(
                            color: theme.secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              "Best Match",
                              "Price: Low to High",
                              "Price: High to Low",
                              "Top Rated",
                              "Newest First"
                            ].map((option) {
                              final isSelected = tempSort == option;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(
                                    option,
                                    style: GoogleFonts.poppins(
                                      color: isSelected
                                          ? Colors.white
                                          : theme.secondaryText,
                                      fontSize: 12,
                                    ),
                                  ),
                                  selected: isSelected,
                                  selectedColor: theme.accentColor,
                                  backgroundColor: theme.cardGradient[0],
                                  onSelected: (_) => setModalState(() {
                                    tempSort = option;
                                  }),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Price Range
                        Text(
                          "Price Range (Rs)",
                          style: GoogleFonts.poppins(
                            color: theme.secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        RangeSlider(
                          values: RangeValues(tempMinPrice, tempMaxPrice),
                          min: 0,
                          max: 200000,
                          divisions: 100,
                          activeColor: theme.accentColor,
                          inactiveColor: theme.iconColor.withOpacity(0.3),
                          labels: RangeLabels(
                            "Rs. ${tempMinPrice.toInt()}",
                            "Rs. ${tempMaxPrice.toInt()}",
                          ),
                          onChanged: (values) {
                            setModalState(() {
                              tempMinPrice = values.start;
                              tempMaxPrice = values.end;
                            });
                          },
                        ),

                        // Rating Stars
                        Text(
                          "Minimum Rating",
                          style: GoogleFonts.poppins(
                            color: theme.secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: List.generate(5, (index) {
                            final starValue = index + 1;
                            return IconButton(
                              onPressed: () {
                                setModalState(() {
                                  tempMinRating = starValue.toDouble();
                                });
                              },
                              icon: Icon(
                                starValue <= tempMinRating
                                    ? Icons.star
                                    : Icons.star_border,
                                color: theme.accentColor,
                                size: 28,
                              ),
                            );
                          }),
                        ),

                        const Spacer(),

                        // Apply Button
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                            ),
                            onPressed: () async {
                              setState(() {
                                sortBy = tempSort;
                                minPrice = tempMinPrice;
                                maxPrice = tempMaxPrice;
                                minRating = tempMinRating;
                              });
                              await _saveFilters();
                              Navigator.pop(context);
                            },
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: themeProvider.buttonGradient,
                                borderRadius: const BorderRadius.all(Radius.circular(16)),
                              ),
                              child: Center(
                                child: Text(
                                  "Apply Filters",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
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
              widget.subcategoryName,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.filter_alt_rounded, color: theme.iconColor),
              onPressed: () => _openFilterSheet(themeProvider),
            ),
          ],
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: _buildQuery().snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(color: theme.accentColor),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Text(
                  "No products found",
                  style: GoogleFonts.poppins(
                    color: theme.secondaryText,
                    fontSize: 16,
                  ),
                ),
              );
            }

            final products = snapshot.data!.docs
                .map((doc) => doc.data() as Map<String, dynamic>)
                .toList();

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                final name = product['name'] ?? 'Unknown';
                final priceValue = product['price'] ?? 0;
                final price = (priceValue is int)
                    ? priceValue.toDouble()
                    : (priceValue as num).toDouble();
                final image = product['image'] ?? '';

                final ratingValue = product['rating'] ?? 0;
                final rating = (ratingValue is int)
                    ? ratingValue.toDouble()
                    : (ratingValue as num).toDouble();

                final soldValue = product['sold'] ?? 0;
                final sold = (soldValue is int)
                    ? soldValue
                    : (soldValue as num).toInt();

                final description =
                    product['description'] ?? 'No description available';

                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(
                        productName: name,
                        productImage: image,
                        productPrice: price,
                        productDescription: description,
                      ),
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: themeProvider.cardGradient,
                      boxShadow: [
                        BoxShadow(
                          color: theme.accentColor.withOpacity(0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: theme.accentGradient[1].withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: image.isNotEmpty
                                ? Image.network(
                              image,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                                : Icon(
                              Icons.image,
                              color: theme.iconColor.withOpacity(0.3),
                              size: 80,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              Text(
                                name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: theme.primaryText,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Rs. ${price.toInt()}",
                                    style: GoogleFonts.poppins(
                                      color: theme.accentColor,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Sold: $sold",
                                    style: GoogleFonts.poppins(
                                      color: theme.secondaryText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "⭐ ${rating.toStringAsFixed(1)}",
                                style: GoogleFonts.poppins(
                                  color: theme.accentColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}