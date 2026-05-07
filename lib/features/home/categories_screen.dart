// categories_screen.dart - CLEAN VERSION (No item count)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/core/theme/theme_provider.dart';
import 'subcategories_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  int _selectedCategory = -1;
  late AnimationController _controller;
  late Animation<double> _animation;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Icon mapping
  final Map<String, IconData> _iconMapping = {
    'phone_iphone': Icons.phone_iphone,
    'watch': Icons.watch,
    'headphones': Icons.headphones,
    'tv': Icons.tv,
    'chair': Icons.chair,
    'laptop_mac': Icons.laptop_mac,
    'sports_esports': Icons.sports_esports,
    'brush': Icons.brush,
    'camera_alt': Icons.camera_alt,
    'lightbulb': Icons.lightbulb,
    'kitchen': Icons.kitchen,
    'directions_bike': Icons.directions_bike,
    'book': Icons.book,
    'toys': Icons.toys,
    'more_horiz': Icons.more_horiz,
    'shopping_bag': Icons.shopping_bag,
    'devices': Icons.devices,
    'home': Icons.home,
    'sports': Icons.sports,
    'star': Icons.star,
    'favorite': Icons.favorite,
    'local_mall': Icons.local_mall,
    'category': Icons.category,
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _animation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateToSubcategories(String categoryLabel, List<String> subcategories) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubcategoriesScreen(
          categoryLabel: categoryLabel,
          subcategories: subcategories,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  IconData _getIcon(String iconKey) {
    return _iconMapping[iconKey] ?? Icons.category;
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
              "Categories",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: Colors.white,
              ),
            ),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('categories').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  color: theme.accentColor,
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.category_outlined,
                      size: 80,
                      color: theme.secondaryText.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No categories available',
                      style: GoogleFonts.poppins(
                        color: theme.secondaryText,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              );
            }

            final categories = snapshot.data!.docs;

            return Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final doc = categories[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final label = data['label'] ?? 'Unknown';
                  final iconKey = data['icon'] ?? 'category';
                  final subcategories = List<String>.from(data['subcategories'] ?? []);
                  final isSelected = _selectedCategory == index;

                  return GestureDetector(
                    onTap: () async {
                      setState(() => _selectedCategory = index);
                      await _navigateToSubcategories(label, subcategories);
                    },
                    child: AnimatedScale(
                      scale: isSelected ? 1.05 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: themeProvider.cardGradient,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.6),
                              offset: const Offset(3, 5),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                            BoxShadow(
                              color: theme.accentGradient[1].withOpacity(0.3),
                              offset: const Offset(-2, -2),
                              blurRadius: 6,
                              spreadRadius: -1,
                            ),
                          ],
                          border: Border.all(
                            color: theme.iconColor.withOpacity(0.2),
                            width: 0.6,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Subtle gloss overlay
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withOpacity(0.06),
                                      Colors.transparent,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                              ),
                            ),
                            // Centered content - ONLY ICON AND LABEL
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: themeProvider.buttonGradient,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.4),
                                        blurRadius: 6,
                                        offset: const Offset(2, 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      _getIcon(iconKey),
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    color: theme.primaryText,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                // REMOVED: Item count display
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}