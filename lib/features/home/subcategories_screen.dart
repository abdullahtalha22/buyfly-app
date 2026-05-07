// subcategories_screen.dart - UPDATED TO USE FIRESTORE DATA
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '/core/theme/theme_provider.dart';
import 'category_detail_screen.dart';

class SubcategoriesScreen extends StatefulWidget {
  final String categoryLabel;
  final List<String> subcategories;

  const SubcategoriesScreen({
    super.key,
    required this.categoryLabel,
    required this.subcategories,
  });

  @override
  State<SubcategoriesScreen> createState() => _SubcategoriesScreenState();
}

class _SubcategoriesScreenState extends State<SubcategoriesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  // Icon mapping for subcategories
  final Map<String, IconData> _subcategoryIcons = {
    // Phones
    'Android Phones': Icons.android,
    'iOS Phones': Icons.phone_iphone,
    'Accessories': Icons.headphones,
    'Refurbished Phones': Icons.restore,

    // Watches
    'Men Watches': Icons.male,
    'Women Watches': Icons.female,
    'Analogue Watches': Icons.watch,
    'Digital Watches': Icons.watch_later,
    'Smart Watches': Icons.watch_rounded,

    // Audio
    'Headphones': Icons.headset,
    'Speakers': Icons.speaker,
    'Earbuds': Icons.headphones_battery,
    'Home Audio': Icons.speaker_group,

    // TVs
    'LED TVs': Icons.tv,
    'OLED TVs': Icons.tv_outlined,
    'QLED TVs': Icons.tv_sharp,
    'Smart TVs': Icons.smart_display,

    // Furniture
    'Sofas': Icons.chair,
    'Chairs': Icons.event_seat,
    'Tables': Icons.table_bar,
    'Beds': Icons.bed,
    'Storage Units': Icons.storage,

    // Laptops
    'Gaming Laptops': Icons.desktop_windows,
    'Business Laptops': Icons.laptop_mac,
    'Ultrabooks': Icons.laptop_chromebook,
    '2-in-1 Laptops': Icons.laptop,

    // Gaming
    'Consoles': Icons.videogame_asset,
    'Games': Icons.gamepad,
    'Gaming Accessories': Icons.headset_mic,
    'VR Gear': Icons.vrpano,

    // Beauty
    'Skincare': Icons.spa,
    'Makeup': Icons.brush,
    'Haircare': Icons.content_cut,
    'Fragrances': Icons.local_florist,

    // Cameras
    'DSLR Cameras': Icons.photo_camera,
    'Mirrorless Cameras': Icons.camera,
    'Action Cameras': Icons.sports_motorsports,
    'Camera Drones': Icons.flight_takeoff,

    // Smart Home
    'Smart Lights': Icons.lightbulb,
    'Home Security': Icons.security,
    'Smart Appliances': Icons.kitchen,
    'Voice Assistants': Icons.voice_chat,

    // Kitchen
    'Appliances': Icons.kitchen,
    'Utensils': Icons.restaurant,
    'Cookware': Icons.set_meal,
    'Kitchen Storage': Icons.inventory_2,

    // Sports
    'Fitness Equipment': Icons.fitness_center,
    'Outdoor Sports': Icons.directions_bike,
    'Indoor Games': Icons.sports_basketball,
    'Team Sports': Icons.sports_soccer,

    // Books
    'Fiction': Icons.book,
    'Non-Fiction': Icons.menu_book,
    'Comics': Icons.auto_stories,
    'Educational': Icons.school,

    // Toys
    'Kids Toys': Icons.toys,
    'Puzzles': Icons.extension,
    'Board Games': Icons.videogame_asset,
    'Learning Toys': Icons.psychology,

    // Others
    'Office Supplies': Icons.business_center,
    'Pet Supplies': Icons.pets,
    'Travel Gear': Icons.luggage,
    'Miscellaneous': Icons.more_horiz,
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.95,
      upperBound: 1.0,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData _getSubcategoryIcon(String subcategoryName) {
    return _subcategoryIcons[subcategoryName] ?? Icons.category;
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
              widget.categoryLabel,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        body: widget.subcategories.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 80,
                color: theme.secondaryText.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                "No subcategories available",
                style: GoogleFonts.poppins(
                  color: theme.secondaryText,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: widget.subcategories.length,
          itemBuilder: (context, index) {
            final subcategoryName = widget.subcategories[index];

            return GestureDetector(
              onTapDown: (_) => _controller.reverse(),
              onTapUp: (_) async {
                _controller.forward();
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryDetailScreen(
                      categoryId: widget.categoryLabel.toLowerCase(),
                      subcategoryId: subcategoryName.toLowerCase().replaceAll(' ', '_'),
                      categoryName: widget.categoryLabel,
                      subcategoryName: subcategoryName,
                    ),
                  ),
                );
              },
              onTapCancel: () => _controller.forward(),
              child: ScaleTransition(
                scale: _animation,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: themeProvider.buttonGradient,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: themeProvider.accentGradient,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          _getSubcategoryIcon(subcategoryName),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          subcategoryName,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: theme.iconColor,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}