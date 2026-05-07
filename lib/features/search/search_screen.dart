import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:buyfly_app/features/home/product_detail_screen.dart';
import 'package:buyfly_app/core/theme/theme_provider.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;
  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String searchQuery = '';
  String sortBy = "Newest First";
  double minPrice = 0;
  double maxPrice = 200000; // Changed from 999999 to match RangeSlider max
  double minRating = 0;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    searchQuery = widget.initialQuery;
    _searchController.text = widget.initialQuery;
    _loadSavedFilters();
  }

  Future<void> _loadSavedFilters() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      sortBy = prefs.getString('sortBy') ?? "Newest First";
      minPrice = prefs.getDouble('minPrice') ?? 0;
      // Clamp maxPrice to ensure it doesn't exceed RangeSlider's max value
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

  Query _buildBaseQuery() {
    Query query = FirebaseFirestore.instance
        .collection('products')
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
      default:
        query = query.orderBy('timestamp', descending: true);
    }
    return query;
  }

  void _openFilterSheet() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = themeProvider.currentTheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        double tempMinPrice = minPrice;
        double tempMaxPrice = maxPrice > 200000 ? 200000 : maxPrice; // Clamp value
        double tempMinRating = minRating;
        String tempSort = sortBy;

        return FractionallySizedBox(
          heightFactor: 0.55,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: themeProvider.cardGradient,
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
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: ShaderMask(
                          shaderCallback: (bounds) =>
                              themeProvider.accentGradient.createShader(bounds),
                          child: Text("Filters",
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              )),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text("Sort By",
                          style: GoogleFonts.poppins(
                              color: theme.secondaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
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
                                label: Text(option,
                                    style: GoogleFonts.poppins(
                                      color: isSelected
                                          ? Colors.white
                                          : theme.secondaryText,
                                      fontSize: 12,
                                    )),
                                selected: isSelected,
                                selectedColor: theme.accentColor,
                                backgroundColor:
                                theme.backgroundGradient.first,
                                onSelected: (_) =>
                                    setModalState(() => tempSort = option),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text("Price Range (Rs)",
                          style: GoogleFonts.poppins(
                              color: theme.secondaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      RangeSlider(
                        values: RangeValues(tempMinPrice, tempMaxPrice),
                        min: 0,
                        max: 200000,
                        divisions: 100,
                        activeColor: theme.accentColor,
                        inactiveColor: Colors.white24,
                        labels: RangeLabels(
                          "Rs. ${tempMinPrice.toInt()}",
                          "Rs. ${tempMaxPrice.toInt()}",
                        ),
                        onChanged: (values) => setModalState(() {
                          tempMinPrice = values.start;
                          tempMaxPrice = values.end;
                        }),
                      ),

                      Text("Minimum Rating",
                          style: GoogleFonts.poppins(
                              color: theme.secondaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      Row(
                        children: List.generate(5, (index) {
                          final starValue = index + 1;
                          return IconButton(
                            onPressed: () => setModalState(
                                    () => tempMinRating = starValue.toDouble()),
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
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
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
                              borderRadius:
                              const BorderRadius.all(Radius.circular(16)),
                            ),
                            child: Center(
                              child: Text("Apply Filters",
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15)),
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
          titleSpacing: 16,
          iconTheme: IconThemeData(color: theme.iconColor),
          title: Container(
            decoration: themeProvider.cardDecoration(),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.poppins(color: theme.primaryText),
              textInputAction: TextInputAction.search,
              onSubmitted: (val) => setState(() => searchQuery = val.trim()),
              onChanged: (val) => setState(() => searchQuery = val.trim()),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search, color: theme.iconColor),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear, color: theme.iconColor),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => searchQuery = '');
                  },
                ),
                hintText: "Search products...",
                hintStyle: GoogleFonts.poppins(
                  color: theme.secondaryText,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.filter_alt_rounded, color: theme.iconColor),
              onPressed: _openFilterSheet,
            ),
          ],
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: _buildBaseQuery().snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(color: theme.accentColor),
              );
            }

            if (!snapshot.hasData) return const SizedBox.shrink();

            final allProducts = snapshot.data!.docs
                .map((doc) => doc.data() as Map<String, dynamic>)
                .toList();

            // 🔹 Apply search filter locally (case-insensitive)
            final filtered = allProducts.where((product) {
              if (searchQuery.isEmpty) return true;
              final name = (product['name'] ?? '').toString().toLowerCase();
              final category =
              (product['category'] ?? '').toString().toLowerCase();
              final sub =
              (product['subcategory'] ?? '').toString().toLowerCase();
              return name.contains(searchQuery.toLowerCase()) ||
                  category.contains(searchQuery.toLowerCase()) ||
                  sub.contains(searchQuery.toLowerCase());
            }).toList();

            if (filtered.isEmpty) {
              return Center(
                child: Text("No products found",
                    style: GoogleFonts.poppins(
                        color: theme.secondaryText, fontSize: 16)),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final product = filtered[index];
                final name = product['name'] ?? 'Unknown';
                final price = product['price'] ?? 0;
                final image = product['image'] ?? '';
                final rating = (product['rating'] ?? 0).toDouble();
                final sold = product['sold'] ?? 0;
                final description =
                    product['description'] ?? 'No description available';

                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        productName: name,
                        productImage: image,
                        productPrice: price.toDouble(),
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
                          color: theme.accentColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16)),
                            child: image.isNotEmpty
                                ? Image.network(image,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[800],
                                    child: Icon(Icons.image_not_supported,
                                        color: theme.iconColor, size: 60),
                                  );
                                })
                                : Icon(Icons.image,
                                color: theme.iconColor, size: 80),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              Text(name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                      color: theme.primaryText,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("Rs. $price",
                                      style: GoogleFonts.poppins(
                                          color: theme.accentColor,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 13)),
                                  const SizedBox(width: 8),
                                  Text("Sold: $sold",
                                      style: GoogleFonts.poppins(
                                          color: theme.secondaryText,
                                          fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text("⭐ ${rating.toStringAsFixed(1)}",
                                  style: GoogleFonts.poppins(
                                      color: theme.accentColor,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12)),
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