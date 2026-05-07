// cart_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '/core/theme/theme_provider.dart';
import 'checkout_screen.dart';
import 'product_detail_screen.dart';
import 'package:buyfly_app/services/notification_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  User? user;
  CollectionReference<Map<String, dynamic>>? cartCollection;
  final Set<String> selectedItems = {};

  @override
  void initState() {
    super.initState();
    _initUser();
  }

  void _initUser() {
    user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      cartCollection = FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('cart');
    }
  }

  Future<void> _removeFromCart(String productId, String name, String imageUrl) async {
    if (cartCollection != null) {
      await cartCollection!.doc(productId).delete();
      await NotificationService.addNotification(
        type: 'cart',
        message: '$name was removed from your cart 🛒',
        productName: name,
        imageUrl: imageUrl,
        targetScreen: 'cart',
      );

      setState(() {
        selectedItems.remove(productId);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.black87,
            content: Text(
              "$name removed from cart 🛒",
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  Future<void> _updateQuantity(String productId, int quantity) async {
    if (cartCollection != null && quantity > 0) {
      await cartCollection!.doc(productId).update({'quantity': quantity});
    } else if (quantity <= 0) {
      await cartCollection!.doc(productId).delete();
    }
  }

  Future<void> _placeOrder(List<Map<String, dynamic>> selectedCartItems) async {
    if (cartCollection != null) {
      for (var item in selectedCartItems) {
        await cartCollection!.doc(item['docId']).delete();
      }
      setState(() => selectedItems.clear());
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    if (user == null || cartCollection == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: theme.accentColor),
        ),
      );
    }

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
              "Your Cart 🛒",
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: cartCollection!.orderBy('timestamp', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(color: theme.accentColor),
              );
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyCart(themeProvider);
            }

            final cartItems = snapshot.data!.docs;

            // Calculate total price of selected items
            double totalPrice = 0.0;
            for (var item in cartItems) {
              if (selectedItems.contains(item.id)) {
                final data = item.data() as Map<String, dynamic>;
                final price = (data['price'] is String)
                    ? double.tryParse(data['price']) ?? 0.0
                    : data['price']?.toDouble() ?? 0.0;
                final quantity = (data['quantity'] ?? 1) as int;
                totalPrice += price * quantity;
              }
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      final data = item.data() as Map<String, dynamic>;

                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: themeProvider.buttonGradient,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Swipe to delete",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.delete_outline,
                                color: Colors.white.withOpacity(0.7),
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                        onDismissed: (_) => _removeFromCart(
                          item.id,
                          data['name'] ?? 'Item',
                          data['image'] ?? '',
                        ),
                        child: _buildCartCard(data, item.id, themeProvider),
                      );
                    },
                  ),
                ),

                // Checkout Button
                if (selectedItems.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      onPressed: () async {
                        final selectedCartItems = cartItems
                            .where((item) => selectedItems.contains(item.id))
                            .map((item) {
                          final data = item.data() as Map<String, dynamic>;
                          data['docId'] = item.id;
                          return data;
                        }).toList();

                        await _placeOrder(selectedCartItems);

                        if (mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CheckoutScreen(
                                selectedItems: selectedCartItems,
                                totalPrice: totalPrice,
                              ),
                            ),
                          );
                        }
                      },
                      child: Align(
                        alignment: Alignment.center,
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: themeProvider.buttonGradient,
                            borderRadius: const BorderRadius.all(Radius.circular(30)),
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            height: 50,
                            width: MediaQuery.of(context).size.width * 0.7,
                            child: Text(
                              "Checkout • Rs. ${totalPrice.toStringAsFixed(0)}",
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
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyCart(ThemeProvider themeProvider) {
    final theme = themeProvider.currentTheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (bounds) =>
                themeProvider.accentGradient.createShader(bounds),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 110,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Your cart is empty",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: theme.primaryText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Add items to start shopping ✨",
            style: GoogleFonts.poppins(
              color: theme.secondaryText,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartCard(
      Map<String, dynamic> data,
      String docId,
      ThemeProvider themeProvider,
      ) {
    final theme = themeProvider.currentTheme;
    final price = (data['price'] is String)
        ? double.tryParse(data['price']) ?? 0.0
        : data['price']?.toDouble() ?? 0.0;
    final quantity = (data['quantity'] ?? 1) as int;
    final isSelected = selectedItems.contains(docId);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: themeProvider.cardGradient,
        boxShadow: [
          BoxShadow(
            color: theme.accentColor.withOpacity(isSelected ? 0.5 : 0.2),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 0),
          ),
          BoxShadow(
            color: theme.accentGradient[1].withOpacity(isSelected ? 0.5 : 0.2),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(
                          productName: data['name'] ?? 'Product',
                          productImage: data['image'] ?? '',
                          productPrice: price,
                          productDescription: data['description'] ?? '',
                        ),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      data['image'] ?? '',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['name'] ?? 'Product',
                        style: GoogleFonts.poppins(
                          color: theme.primaryText,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Rs. ${(price * quantity).toStringAsFixed(0)}",
                        style: GoogleFonts.poppins(
                          color: theme.accentColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _quantityButton(Icons.remove, () {
                            if (quantity > 1) _updateQuantity(docId, quantity - 1);
                          }, themeProvider),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              quantity.toString(),
                              style: GoogleFonts.poppins(
                                color: theme.primaryText,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          _quantityButton(Icons.add, () {
                            _updateQuantity(docId, quantity + 1);
                          }, themeProvider),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Row(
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
                Icon(
                  Icons.delete_outline,
                  color: theme.secondaryText,
                  size: 16,
                ),
              ],
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: InkWell(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    selectedItems.remove(docId);
                  } else {
                    selectedItems.add(docId);
                  }
                });
              },
              child: Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected
                    ? theme.accentColor
                    : theme.iconColor.withOpacity(0.5),
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantityButton(
      IconData icon,
      VoidCallback onPressed,
      ThemeProvider themeProvider,
      ) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: themeProvider.buttonGradient,
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}