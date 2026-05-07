// products_page.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _categoryFilter;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Cloudinary configuration
  late CloudinaryPublic cloudinary;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // Initialize Cloudinary with your credentials
    cloudinary = CloudinaryPublic('drejyszit', 'upload', cache: false);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<String> _uploadImageToCloudinary(Uint8List imageBytes, String fileName) async {
    try {
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          imageBytes,
          identifier: fileName,
          folder: 'products',
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      return response.secureUrl;
    } catch (e) {
      print('Cloudinary upload error: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<void> _addProduct() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedCategory;
    String? selectedSubcategory;
    List<String> availableSubcategories = [];
    List<Map<String, dynamic>> colors = [];

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 700,
            height: MediaQuery.of(context).size.height * 0.85,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1a1a2e),
                  const Color(0xFF16213e),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber, Colors.amber.shade700],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add_shopping_cart, color: Colors.black),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Add New Product',
                      style: GoogleFonts.orbitron(
                        color: Colors.amber,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Name
                        _buildLabel('Product Name'),
                        _buildTextField(nameController, 'e.g., iPhone 15 Pro'),

                        const SizedBox(height: 16),

                        // Price
                        _buildLabel('Price (Rs)'),
                        _buildTextField(
                          priceController,
                          'e.g., 299999',
                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 16),

                        // Category Selection
                        _buildLabel('Category'),
                        StreamBuilder<QuerySnapshot>(
                          stream: _firestore.collection('categories').snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const CircularProgressIndicator();
                            }

                            final categories = snapshot.data!.docs
                                .map((doc) => doc['label'] as String)
                                .toList();

                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.3),
                                ),
                              ),
                              child: DropdownButton<String>(
                                value: selectedCategory,
                                hint: Text(
                                  'Select Category',
                                  style: GoogleFonts.poppins(color: Colors.white38),
                                ),
                                isExpanded: true,
                                dropdownColor: const Color(0xFF1a1a2e),
                                underline: const SizedBox(),
                                style: GoogleFonts.poppins(color: Colors.white),
                                items: categories.map((cat) {
                                  return DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  );
                                }).toList(),
                                onChanged: (value) async {
                                  // Fetch subcategories when category changes
                                  final subs = await _getSubcategoriesFromFirestore(value!);
                                  setDialogState(() {
                                    selectedCategory = value;
                                    selectedSubcategory = null;
                                    availableSubcategories = subs;
                                  });
                                },
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 16),

                        // Subcategory Selection
                        if (selectedCategory != null) ...[
                          _buildLabel('Subcategory'),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            child: availableSubcategories.isEmpty
                                ? Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                'No subcategories available for this category',
                                style: GoogleFonts.poppins(color: Colors.white38),
                              ),
                            )
                                : DropdownButton<String>(
                              value: selectedSubcategory,
                              hint: Text(
                                'Select Subcategory',
                                style: GoogleFonts.poppins(color: Colors.white38),
                              ),
                              isExpanded: true,
                              dropdownColor: const Color(0xFF1a1a2e),
                              underline: const SizedBox(),
                              style: GoogleFonts.poppins(color: Colors.white),
                              items: availableSubcategories.map((sub) {
                                return DropdownMenuItem(
                                  value: sub,
                                  child: Text(sub),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() => selectedSubcategory = value);
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Description
                        _buildLabel('Description'),
                        TextField(
                          controller: descriptionController,
                          maxLines: 4,
                          style: GoogleFonts.poppins(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Enter detailed product description...',
                            hintStyle: GoogleFonts.poppins(color: Colors.white38),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Colors.amber,
                                width: 2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Colors Section
                        Row(
                          children: [
                            Text(
                              'Color Variants',
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: () async {
                                await _addColorVariant(setDialogState, colors);
                              },
                              icon: const Icon(Icons.add, size: 16),
                              label: Text(
                                'Add Color',
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.withOpacity(0.2),
                                foregroundColor: Colors.amber,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Display Colors
                        if (colors.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.amber.withOpacity(0.2),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'No color variants added yet',
                                style: GoogleFonts.poppins(
                                  color: Colors.white38,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          )
                        else
                          ...colors.asMap().entries.map((entry) {
                            final index = entry.key;
                            final color = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: _parseColor(color['code']),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        color['name'],
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: () async {
                                          await _editColorVariant(
                                            setDialogState,
                                            colors,
                                            index,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.edit,
                                          size: 18,
                                          color: Colors.blue,
                                        ),
                                        tooltip: 'Edit',
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          setDialogState(() => colors.removeAt(index));
                                        },
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 18,
                                          color: Colors.red,
                                        ),
                                        tooltip: 'Delete',
                                      ),
                                    ],
                                  ),
                                  if (color['images'] != null &&
                                      (color['images'] as List).isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: (color['images'] as List)
                                          .map((url) => url.toString())
                                          .map((url) {
                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: Image.network(
                                            url,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                                  width: 60,
                                                  height: 60,
                                                  color: Colors.grey[800],
                                                ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList(),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        await _saveProduct(
                          nameController.text,
                          priceController.text,
                          descriptionController.text,
                          selectedCategory,
                          selectedSubcategory,
                          colors,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Add Product',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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

  Future<void> _editProduct(String docId, Map<String, dynamic> existingData) async {
    final nameController = TextEditingController(text: existingData['name']);
    final priceController = TextEditingController(text: existingData['price'].toString());
    final descriptionController = TextEditingController(text: existingData['description']);
    String? selectedCategory = existingData['category'];
    String? selectedSubcategory = existingData['subcategory'];
    // FIXED: Proper type conversion for colors array with images
    List<Map<String, dynamic>> colors = [];
    if (existingData['colors'] != null && existingData['colors'] is List) {
      colors = (existingData['colors'] as List).map((colorItem) {
        if (colorItem is Map) {
          final colorMap = Map<String, dynamic>.from(colorItem as Map);
          // Convert images array properly - THIS IS THE KEY FIX
          if (colorMap['images'] != null && colorMap['images'] is List) {
            colorMap['images'] = (colorMap['images'] as List)
                .map((img) => img.toString())
                .toList();
          }
          return colorMap;
        }
        return <String, dynamic>{};
      }).toList();
    }
    List<String> availableSubcategories = [];
    if (selectedCategory != null) {
      availableSubcategories = await _getSubcategoriesFromFirestore(selectedCategory);
    }

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 700,
            height: MediaQuery.of(context).size.height * 0.85,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1a1a2e),
                  const Color(0xFF16213e),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber, Colors.amber.shade700],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.edit, color: Colors.black),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Edit Product',
                      style: GoogleFonts.orbitron(
                        color: Colors.amber,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Name
                        _buildLabel('Product Name'),
                        _buildTextField(nameController, 'e.g., iPhone 15 Pro'),

                        const SizedBox(height: 16),

                        // Price
                        _buildLabel('Price (Rs)'),
                        _buildTextField(
                          priceController,
                          'e.g., 299999',
                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 16),

                        // Category Selection
                        _buildLabel('Category'),
                        StreamBuilder<QuerySnapshot>(
                          stream: _firestore.collection('categories').snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const CircularProgressIndicator();
                            }

                            final categories = snapshot.data!.docs
                                .map((doc) => doc['label'] as String)
                                .toList();

                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.3),
                                ),
                              ),
                              child: DropdownButton<String>(
                                value: selectedCategory,
                                hint: Text(
                                  'Select Category',
                                  style: GoogleFonts.poppins(color: Colors.white38),
                                ),
                                isExpanded: true,
                                dropdownColor: const Color(0xFF1a1a2e),
                                underline: const SizedBox(),
                                style: GoogleFonts.poppins(color: Colors.white),
                                items: categories.map((cat) {
                                  return DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  );
                                }).toList(),
                                onChanged: (value) async {
                                  final subs = await _getSubcategoriesFromFirestore(value!);
                                  setDialogState(() {
                                    selectedCategory = value;
                                    selectedSubcategory = null;
                                    availableSubcategories = subs;
                                  });
                                },
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 16),

                        // Subcategory Selection
                        if (selectedCategory != null) ...[
                          _buildLabel('Subcategory'),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            child: availableSubcategories.isEmpty
                                ? Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                'No subcategories available',
                                style: GoogleFonts.poppins(color: Colors.white38),
                              ),
                            )
                                : DropdownButton<String>(
                              value: selectedSubcategory,
                              hint: Text(
                                'Select Subcategory',
                                style: GoogleFonts.poppins(color: Colors.white38),
                              ),
                              isExpanded: true,
                              dropdownColor: const Color(0xFF1a1a2e),
                              underline: const SizedBox(),
                              style: GoogleFonts.poppins(color: Colors.white),
                              items: availableSubcategories.map((sub) {
                                return DropdownMenuItem(
                                  value: sub,
                                  child: Text(sub),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() => selectedSubcategory = value);
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Description
                        _buildLabel('Description'),
                        TextField(
                          controller: descriptionController,
                          maxLines: 4,
                          style: GoogleFonts.poppins(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Enter detailed product description...',
                            hintStyle: GoogleFonts.poppins(color: Colors.white38),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Colors.amber,
                                width: 2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Colors Section
                        Row(
                          children: [
                            Text(
                              'Color Variants',
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: () async {
                                await _addColorVariant(setDialogState, colors);
                              },
                              icon: const Icon(Icons.add, size: 16),
                              label: Text(
                                'Add Color',
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.withOpacity(0.2),
                                foregroundColor: Colors.amber,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Display Colors
                        if (colors.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.amber.withOpacity(0.2),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'No color variants added yet',
                                style: GoogleFonts.poppins(
                                  color: Colors.white38,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          )
                        else
                          ...colors.asMap().entries.map((entry) {
                            final index = entry.key;
                            final color = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: _parseColor(color['code']),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        color['name'],
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: () async {
                                          await _editColorVariant(
                                            setDialogState,
                                            colors,
                                            index,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.edit,
                                          size: 18,
                                          color: Colors.blue,
                                        ),
                                        tooltip: 'Edit',
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          setDialogState(() => colors.removeAt(index));
                                        },
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 18,
                                          color: Colors.red,
                                        ),
                                        tooltip: 'Delete',
                                      ),
                                    ],
                                  ),
                                  if (color['images'] != null &&
                                      (color['images'] as List).isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: (color['images'] as List)
                                          .map((url) => url.toString())
                                          .map((url) {
                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: Image.network(
                                            url,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                                  width: 60,
                                                  height: 60,
                                                  color: Colors.grey[800],
                                                ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList(),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        await _updateProduct(
                          docId,
                          nameController.text,
                          priceController.text,
                          descriptionController.text,
                          selectedCategory,
                          selectedSubcategory,
                          colors,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Update Product',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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

  Future<void> _updateProduct(
      String docId,
      String name,
      String price,
      String description,
      String? category,
      String? subcategory,
      List<Map<String, dynamic>> colors,
      ) async {
    if (name.trim().isEmpty ||
        price.trim().isEmpty ||
        category == null ||
        subcategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (colors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one color variant'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final numericPrice = double.tryParse(price) ?? 0;

      await _firestore.collection('products').doc(docId).update({
        'name': name.trim(),
        'price': numericPrice,
        'description': description.trim(),
        'category': category,
        'subcategory': subcategory,
        'colors': colors,
        'image': colors.isNotEmpty &&
            colors[0]['images'] != null &&
            (colors[0]['images'] as List).isNotEmpty
            ? colors[0]['images'][0]
            : '',
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product "$name" updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating product: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addColorVariant(
      StateSetter setDialogState,
      List<Map<String, dynamic>> colors,
      ) async {
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    List<String> uploadedImages = [];
    bool isUploading = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setColorDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1a1a2e),
                  const Color(0xFF16213e),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Add Color Variant',
                      style: GoogleFonts.orbitron(
                        color: Colors.amber,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildLabel('Color Name'),
                _buildTextField(nameController, 'e.g., Midnight Blue'),

                const SizedBox(height: 16),

                _buildLabel('Color Code'),
                _buildTextField(
                  codeController,
                  'e.g., #0000FF or Blue',
                ),

                const SizedBox(height: 16),

                _buildLabel('Images (Max 7)'),
                const SizedBox(height: 8),

                ElevatedButton.icon(
                  onPressed: (uploadedImages.length >= 7 || isUploading)
                      ? null
                      : () async {
                    final picker = ImagePicker();
                    try {
                      final pickedImages = await picker.pickMultiImage(
                        imageQuality: 80,
                      );

                      if (pickedImages.isNotEmpty) {
                        setColorDialogState(() => isUploading = true);

                        for (var image in pickedImages) {
                          if (uploadedImages.length >= 7) break;

                          try {
                            final bytes = await image.readAsBytes();

                            // Show uploading indicator
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Uploading image ${uploadedImages.length + 1}...',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.blue,
                                ),
                              );
                            }

                            final url = await _uploadImageToCloudinary(
                              bytes,
                              image.name,
                            );

                            setColorDialogState(() {
                              uploadedImages.add(url);
                            });

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Image ${uploadedImages.length} uploaded successfully!',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            print('Error uploading image: $e');
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error uploading image: $e'),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          }
                        }

                        setColorDialogState(() => isUploading = false);
                      }
                    } catch (e) {
                      print('Error picking images: $e');
                      setColorDialogState(() => isUploading = false);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error picking images: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  icon: isUploading
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.upload, size: 16),
                  label: Text(
                    isUploading
                        ? 'Uploading...'
                        : 'Upload Images (${uploadedImages.length}/7)',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.withOpacity(0.2),
                    foregroundColor: Colors.amber,
                  ),
                ),

                const SizedBox(height: 12),

                if (uploadedImages.isNotEmpty)
                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.amber.withOpacity(0.3),
                      ),
                    ),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: uploadedImages.length,
                      itemBuilder: (context, index) {
                        return Stack(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  uploadedImages[index],
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 8,
                              child: IconButton(
                                onPressed: () {
                                  setColorDialogState(() {
                                    uploadedImages.removeAt(index);
                                  });
                                },
                                icon: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (nameController.text.trim().isEmpty ||
                            codeController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please fill all fields'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        if (uploadedImages.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please upload at least one image'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        setDialogState(() {
                          colors.add({
                            'name': nameController.text.trim(),
                            'code': codeController.text.trim(),
                            'images': uploadedImages,
                          });
                        });

                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Color "${nameController.text.trim()}" added successfully!',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        'Add',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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

  Future<void> _editColorVariant(
      StateSetter setDialogState,
      List<Map<String, dynamic>> colors,
      int colorIndex,
      ) async {
    final existingColor = colors[colorIndex];
    final nameController = TextEditingController(text: existingColor['name']);
    final codeController = TextEditingController(text: existingColor['code']);
    List<String> uploadedImages = List<String>.from(existingColor['images'] ?? []);
    bool isUploading = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setColorDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1a1a2e),
                  const Color(0xFF16213e),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Edit Color Variant',
                      style: GoogleFonts.orbitron(
                        color: Colors.amber,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildLabel('Color Name'),
                _buildTextField(nameController, 'e.g., Midnight Blue'),

                const SizedBox(height: 16),

                _buildLabel('Color Code'),
                _buildTextField(
                  codeController,
                  'e.g., #0000FF or Blue',
                ),

                const SizedBox(height: 16),

                _buildLabel('Images (Max 7)'),
                const SizedBox(height: 8),

                ElevatedButton.icon(
                  onPressed: (uploadedImages.length >= 7 || isUploading)
                      ? null
                      : () async {
                    final picker = ImagePicker();
                    try {
                      final pickedImages = await picker.pickMultiImage(
                        imageQuality: 80,
                      );

                      if (pickedImages.isNotEmpty) {
                        setColorDialogState(() => isUploading = true);

                        for (var image in pickedImages) {
                          if (uploadedImages.length >= 7) break;

                          try {
                            final bytes = await image.readAsBytes();

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Uploading image ${uploadedImages.length + 1}...',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.blue,
                                ),
                              );
                            }

                            final url = await _uploadImageToCloudinary(
                              bytes,
                              image.name,
                            );

                            setColorDialogState(() {
                              uploadedImages.add(url);
                            });

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Image ${uploadedImages.length} uploaded successfully!',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            print('Error uploading image: $e');
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error uploading image: $e'),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          }
                        }

                        setColorDialogState(() => isUploading = false);
                      }
                    } catch (e) {
                      print('Error picking images: $e');
                      setColorDialogState(() => isUploading = false);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error picking images: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  icon: isUploading
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.upload, size: 16),
                  label: Text(
                    isUploading
                        ? 'Uploading...'
                        : 'Upload More Images (${uploadedImages.length}/7)',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.withOpacity(0.2),
                    foregroundColor: Colors.amber,
                  ),
                ),

                const SizedBox(height: 12),

                if (uploadedImages.isNotEmpty)
                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.amber.withOpacity(0.3),
                      ),
                    ),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: uploadedImages.length,
                      itemBuilder: (context, index) {
                        return Stack(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  uploadedImages[index],
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 8,
                              child: IconButton(
                                onPressed: () {
                                  setColorDialogState(() {
                                    uploadedImages.removeAt(index);
                                  });
                                },
                                icon: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (nameController.text.trim().isEmpty ||
                            codeController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please fill all fields'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        if (uploadedImages.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please upload at least one image'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        setDialogState(() {
                          colors[colorIndex] = {
                            'name': nameController.text.trim(),
                            'code': codeController.text.trim(),
                            'images': uploadedImages,
                          };
                        });

                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Color "${nameController.text.trim()}" updated successfully!',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        'Update',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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

  Future<void> _saveProduct(
      String name,
      String price,
      String description,
      String? category,
      String? subcategory,
      List<Map<String, dynamic>> colors,
      ) async {
    if (name.trim().isEmpty ||
        price.trim().isEmpty ||
        category == null ||
        subcategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (colors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one color variant'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final numericPrice = double.tryParse(price) ?? 0;

      await _firestore.collection('products').add({
        'name': name.trim(),
        'price': numericPrice,
        'description': description.trim(),
        'category': category,
        'subcategory': subcategory,
        'colors': colors,
        'image': colors.isNotEmpty &&
            colors[0]['images'] != null &&
            (colors[0]['images'] as List).isNotEmpty
            ? colors[0]['images'][0]
            : '',
        'rating': 0.0,
        'sold': 0,
        'ratingCount': 0,
        'ratingScore': 0,
        'ratingSum': 0,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product "$name" added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding product: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteProduct(String docId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Product',
          style: GoogleFonts.orbitron(color: Colors.amber),
        ),
        content: Text(
          'Are you sure you want to delete "$name"? This action cannot be undone.',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Delete', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestore.collection('products').doc(docId).delete();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Product "$name" deleted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting product: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Color _parseColor(String colorCode) {
    try {
      if (colorCode.startsWith('#')) {
        return Color(int.parse(colorCode.replaceFirst('#', '0xFF')));
      }
      return Colors.grey;
    } catch (_) {
      return Colors.grey;
    }
  }

  // FIXED: Fetch subcategories from Firestore instead of hardcoded map
  Future<List<String>> _getSubcategoriesFromFirestore(String categoryLabel) async {
    try {
      final doc = await _firestore.collection('categories').doc(categoryLabel).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        if (data['subcategories'] != null && data['subcategories'] is List) {
          return List<String>.from(data['subcategories']);
        }
      }
    } catch (e) {
      print('Error fetching subcategories: $e');
    }
    return [];
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String hint, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.white38),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.amber.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.amber.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.amber, width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0a0a0f),
              const Color(0xFF1a1a2e).withOpacity(0.8),
              const Color(0xFF0a0a0f),
            ],
          ),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.amber.withOpacity(0.2), Colors.transparent],
                ),
                border: Border(
                  bottom: BorderSide(color: Colors.amber.withOpacity(0.3)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.amber, Colors.amber.shade700],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.inventory, color: Colors.black, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Products Management',
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      StreamBuilder<QuerySnapshot>(
                        stream: _firestore.collection('products').snapshots(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.docs.length ?? 0;
                          return Text(
                            'Total: $count products',
                            style: GoogleFonts.robotoMono(
                              color: Colors.amber,
                              fontSize: 14,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _addProduct,
                    icon: const Icon(Icons.add, size: 20),
                    label: Text('Add Product', style: GoogleFonts.poppins()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filters
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.withOpacity(0.05), Colors.transparent],
                ),
                border: Border(
                  bottom: BorderSide(color: Colors.amber.withOpacity(0.2)),
                ),
              ),
              child: Row(
                children: [
                  // Search
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _searchController,
                      style: GoogleFonts.poppins(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        hintStyle: GoogleFonts.poppins(color: Colors.white38),
                        prefixIcon: const Icon(Icons.search, color: Colors.amber),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.amber.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.amber.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.amber, width: 2),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() => _searchQuery = value.toLowerCase());
                      },
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Category Filter
                  StreamBuilder<QuerySnapshot>(
                    stream: _firestore.collection('categories').snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();

                      final categories = snapshot.data!.docs
                          .map((doc) => doc['label'] as String)
                          .toList();

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber.withOpacity(0.3)),
                        ),
                        child: DropdownButton<String>(
                          value: _categoryFilter,
                          hint: Text(
                            'All Categories',
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          icon: const Icon(Icons.filter_list, color: Colors.amber, size: 18),
                          underline: const SizedBox(),
                          dropdownColor: const Color(0xFF1a1a2e),
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                          items: categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _categoryFilter = value);
                          },
                        ),
                      );
                    },
                  ),

                  if (_categoryFilter != null) ...[
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() => _categoryFilter = null);
                      },
                      icon: const Icon(Icons.clear, size: 14),
                      label: Text('Clear', style: GoogleFonts.poppins(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.2),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Products Grid
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _categoryFilter != null
                    ? _firestore
                    .collection('products')
                    .where('category', isEqualTo: _categoryFilter)
                    .snapshots()
                    : _firestore.collection('products').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.amber),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 80,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No products yet',
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Click "Add Product" to create your first product',
                            style: GoogleFonts.poppins(
                              color: Colors.white38,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  var products = snapshot.data!.docs;
                  if (_searchQuery.isNotEmpty) {
                    products = products.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = (data['name'] ?? '').toString().toLowerCase();
                      final category = (data['category'] ?? '').toString().toLowerCase();
                      return name.contains(_searchQuery) ||
                          category.contains(_searchQuery);
                    }).toList();
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final doc = products[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final name = data['name'] ?? 'Unknown';
                      final price = data['price'] ?? 0;
                      final image = data['image'] ?? '';
                      final category = data['category'] ?? '';
                      final subcategory = data['subcategory'] ?? '';
                      final rating = (data['rating'] ?? 0.0).toDouble();
                      final sold = data['sold'] ?? 0;

                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1a1a2e),
                              const Color(0xFF16213e),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.amber.withOpacity(0.3),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image
                            Expanded(
                              flex: 3,
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(16),
                                    ),
                                    child: image.isNotEmpty
                                        ? Image.network(
                                      image,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          Container(
                                            color: Colors.grey[800],
                                            child: const Icon(
                                              Icons.image_not_supported,
                                              color: Colors.white38,
                                              size: 40,
                                            ),
                                          ),
                                    )
                                        : Container(
                                      color: Colors.grey[800],
                                      child: const Icon(
                                        Icons.image,
                                        color: Colors.white38,
                                        size: 40,
                                      ),
                                    ),
                                  ),

                                  // Action buttons
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Row(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: IconButton(
                                            onPressed: () async {
                                              // Edit product functionality
                                              await _editProduct(doc.id, data);
                                            },
                                            icon: const Icon(
                                              Icons.edit,
                                              size: 18,
                                              color: Colors.blue,
                                            ),
                                            tooltip: 'Edit',
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: IconButton(
                                            onPressed: () =>
                                                _deleteProduct(doc.id, name),
                                            icon: const Icon(
                                              Icons.delete,
                                              size: 18,
                                              color: Colors.red,
                                            ),
                                            tooltip: 'Delete',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Product Info
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$category • $subcategory',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          rating.toStringAsFixed(1),
                                          style: GoogleFonts.poppins(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '• $sold sold',
                                          style: GoogleFonts.poppins(
                                            color: Colors.white54,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.amber,
                                            Colors.amber.shade700,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Rs. ${price.toStringAsFixed(0)}',
                                        style: GoogleFonts.robotoMono(
                                          color: Colors.black,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}