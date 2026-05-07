// checkout_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:buyfly_app/features//orders_screen.dart';
import 'package:buyfly_app/services/notification_service.dart';
import 'package:buyfly_app/core/theme/theme_provider.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> selectedItems;
  final double totalPrice;

  const CheckoutScreen({
    super.key,
    required this.selectedItems,
    required this.totalPrice,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String name = "";
  String phone = "";
  String address = "";
  String selectedPayment = "Cash on Delivery";
  bool isPlacingOrder = false;

  late List<Map<String, dynamic>> selectedItems;
  late double totalPrice;

  Map<String, double> productRatings = {};

  @override
  void initState() {
    super.initState();
    selectedItems = List<Map<String, dynamic>>.from(widget.selectedItems);
    totalPrice = widget.totalPrice;
    _fetchUserAddress();
    _fetchProductRatings();
  }

  Future<void> _fetchUserAddress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (doc.exists) {
      setState(() {
        name = doc['name'] ?? '';
        phone = doc['phone'] ?? '';
        address = doc['address'] ?? '';
      });
    }
  }

  Future<void> _fetchProductRatings() async {
    final firestore = FirebaseFirestore.instance;

    for (var item in selectedItems) {
      final productId = (item['id'] ?? '').toString();
      final productName = (item['name'] ?? '').toString();

      if (productId.isEmpty && productName.isEmpty) continue;

      try {
        DocumentSnapshot<Map<String, dynamic>>? productDoc;

        if (productId.isNotEmpty) {
          productDoc = await firestore.collection('products').doc(productId).get();
        }

        if (productDoc == null || !productDoc.exists) {
          final query = await firestore
              .collection('products')
              .where('name', isEqualTo: productName)
              .limit(1)
              .get();

          if (query.docs.isNotEmpty) {
            productDoc = query.docs.first;
          }
        }

        if (productDoc != null && productDoc.exists) {
          final rating = productDoc.data()?['rating'] ?? 0.0;
          setState(() {
            productRatings[productId.isNotEmpty ? productId : productName] = (rating as num).toDouble();
          });
        }
      } catch (e) {
        debugPrint("⚠️ Error fetching rating for ${item['name']}: $e");
      }
    }
  }

  Future<void> _editAddressDialog() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final nameController = TextEditingController(text: name);
    final phoneController = TextEditingController(text: phone);
    final addressController = TextEditingController(text: address);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: themeProvider.currentTheme.cardGradient[0],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: ShaderMask(
          shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
          child: Text("Edit Delivery Info",
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _inputField("Full Name", nameController, themeProvider),
              const SizedBox(height: 12),
              _inputField("Mobile Number", phoneController, themeProvider, keyboard: TextInputType.phone),
              const SizedBox(height: 12),
              _inputField("Complete Address", addressController, themeProvider, maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: themeProvider.currentTheme.accentColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                  'name': nameController.text,
                  'phone': phoneController.text,
                  'address': addressController.text,
                });
              }
              setState(() {
                name = nameController.text;
                phone = phoneController.text;
                address = addressController.text;
              });
              Navigator.pop(context);
            },
            child: Text("Save",
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showPaymentBottomSheet() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final paymentOptions = ["Cash on Delivery"];
    showModalBottomSheet(
      context: context,
      backgroundColor: themeProvider.currentTheme.cardGradient[0],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Select Payment Method",
                  style: GoogleFonts.poppins(color: themeProvider.currentTheme.primaryText, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              ...paymentOptions.map((method) {
                return RadioListTile<String>(
                  value: method,
                  groupValue: selectedPayment,
                  activeColor: themeProvider.currentTheme.accentColor,
                  onChanged: (val) {
                    setState(() => selectedPayment = val!);
                    Navigator.pop(context);
                  },
                  title: Text(method, style: GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText, fontSize: 14)),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _placeOrder() async {
    if (isPlacingOrder) return;
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.black87,
        content: Text(
          "Please add your delivery address first ⚠️",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ));
      return;
    }

    setState(() => isPlacingOrder = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => isPlacingOrder = false);
      return;
    }

    const shippingFee = 200.0;
    final totalAmount = totalPrice + shippingFee;

    try {
      final ordersRef = FirebaseFirestore.instance.collection('orders');
      final orderData = {
        'userId': user.uid,
        'userName': name,
        'phone': phone,
        'address': address,
        'paymentMethod': selectedPayment,
        'items': selectedItems,
        'totalAmount': totalAmount,
        'status': 'Pending',
        'createdAt': Timestamp.now(),
        'history': [
          {'status': 'Pending', 'timestamp': Timestamp.now()}
        ],
      };

      final docRef = await ordersRef.add(orderData);
      final orderId = docRef.id;

      await NotificationService.addNotification(
        type: 'order',
        message: 'Your order for ${selectedItems.length} item(s) has been placed successfully! 🎉',
        productId: orderId,
        productName: '${selectedItems.length} items',
        imageUrl: selectedItems.isNotEmpty ? selectedItems[0]['image'] : '',
        targetScreen: 'orders',
      );

      final firestore = FirebaseFirestore.instance;
      for (var item in selectedItems) {
        final productId = (item['id'] ?? '').toString();
        final productName = (item['name'] ?? '').toString();
        final quantity = (item['quantity'] ?? 1) as int;

        DocumentReference<Map<String, dynamic>>? productRef;

        if (productId.isNotEmpty) {
          productRef = firestore.collection('products').doc(productId);
        } else if (productName.isNotEmpty) {
          final query = await firestore
              .collection('products')
              .where('name', isEqualTo: productName)
              .limit(1)
              .get();
          if (query.docs.isNotEmpty) {
            productRef = query.docs.first.reference;
          }
        }

        if (productRef != null) {
          await firestore.runTransaction((txn) async {
            final snapshot = await txn.get(productRef!);
            if (snapshot.exists) {
              final currentSold = (snapshot.data()?['sold'] ?? 0) as num;
              txn.update(productRef!, {'sold': currentSold + quantity});
            }
          });
        }
      }

      for (var item in selectedItems) {
        final productId = item['id'];
        if (productId != null) {
          try {
            await firestore
                .collection('users')
                .doc(user.uid)
                .collection('cart')
                .doc(productId)
                .delete();
          } catch (_) {}
        }
      }

      setState(() => isPlacingOrder = false);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.black87,
        content: Text(
          "Order placed successfully ✅",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ));

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrdersScreen(initialOrderId: orderId),
        ),
      );
    } catch (e) {
      setState(() => isPlacingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.black87,
        content: Text(
          "Failed to place order ❌: $e",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ));
    }
  }

  void _removeItem(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final item = selectedItems[index];
    final itemTotal = (double.tryParse(item['price'].toString()) ?? 0) * (item['quantity'] ?? 1);

    setState(() {
      totalPrice -= itemTotal;
      selectedItems.removeAt(index);
    });

    final productId = item['id'];
    if (productId != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('cart')
            .doc(productId)
            .delete();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.black87,
          content: Text("Failed to remove item from cart ❌",
              style: GoogleFonts.poppins(color: Colors.white)),
        ));
      }
    }
  }

  Color _parseColor(String colorCode) {
    try {
      return Color(int.parse(colorCode.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    const shippingFee = 200.0;
    final grandTotal = totalPrice + shippingFee;

    return Container(
      decoration: BoxDecoration(gradient: themeProvider.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: themeProvider.currentTheme.iconColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: ShaderMask(
            shaderCallback: (bounds) => themeProvider.accentGradient.createShader(bounds),
            child: Text("Checkout",
                style: GoogleFonts.poppins(
                    color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20)),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 80),
              child: ListView(
                children: [
                  _infoCard(_addressSummary(), themeProvider),
                  const SizedBox(height: 12),
                  ...List.generate(selectedItems.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _gradientProductCard(selectedItems[index], index, themeProvider),
                    );
                  }),
                  const SizedBox(height: 12),
                  _infoCard(_paymentSummary(themeProvider), themeProvider),
                  const SizedBox(height: 12),
                  _infoCard(_summary(grandTotal, shippingFee, themeProvider), themeProvider),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: themeProvider.cardDecoration(radius: 24),
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: SafeArea(
                  top: false,
                  child: _gradientButton(
                    isPlacingOrder ? "Placing Order..." : "Place Order",
                    isPlacingOrder ? null : _placeOrder,
                    themeProvider,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gradientProductCard(Map<String, dynamic> item, int index, ThemeProvider themeProvider) {
    final productId = (item['id'] ?? '').toString();
    final key = productId.isNotEmpty ? productId : (item['name'] ?? '');
    final rating = productRatings[key] ?? 0.0;

    final selectedColor = (item['selectedColor'] ?? '').toString();
    final colorCode = (item['colorCode'] ?? '').toString();
    final hasColor = selectedColor.isNotEmpty && colorCode.isNotEmpty;

    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.redAccent.withOpacity(0.25), Colors.transparent],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Swipe to delete",
              style: TextStyle(color: themeProvider.currentTheme.secondaryText, fontSize: 12, fontStyle: FontStyle.italic),
            ),
            const SizedBox(width: 4),
            Icon(Icons.delete_outline, color: themeProvider.currentTheme.iconColor, size: 22),
          ],
        ),
      ),
      onDismissed: (_) => _removeItem(index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          gradient: themeProvider.accentGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        padding: const EdgeInsets.all(3),
        child: Container(
          decoration: themeProvider.cardDecoration(radius: 17),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Row(
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item['image'] ?? '',
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Icon(Icons.image_not_supported, color: themeProvider.currentTheme.secondaryText, size: 40),
                    ),
                  ),
                  if (hasColor)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _parseColor(colorCode),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] ?? 'Product',
                      style: GoogleFonts.poppins(
                        color: themeProvider.currentTheme.primaryText,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (hasColor)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _parseColor(colorCode).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: _parseColor(colorCode),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24, width: 1),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                selectedColor,
                                style: GoogleFonts.poppins(
                                  color: themeProvider.currentTheme.accentColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      children: [
                        Text(
                          "Rs. ${(double.tryParse(item['price'].toString()) ?? 0).toStringAsFixed(0)}",
                          style: GoogleFonts.poppins(
                            color: themeProvider.currentTheme.primaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "  x${item['quantity'] ?? 1}",
                          style: GoogleFonts.poppins(
                            color: themeProvider.currentTheme.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.star, color: themeProvider.currentTheme.accentColor, size: 14),
                        const SizedBox(width: 3),
                        Text(
                          rating.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            color: themeProvider.currentTheme.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.arrow_back_ios,
                    color: themeProvider.currentTheme.iconColor.withOpacity(0.3),
                    size: 16,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Swipe",
                    style: GoogleFonts.poppins(
                      color: themeProvider.currentTheme.secondaryText.withOpacity(0.3),
                      fontSize: 9,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(Widget child, ThemeProvider themeProvider) => Container(
    width: double.infinity,
    decoration: themeProvider.cardDecoration(),
    padding: const EdgeInsets.all(16),
    child: child,
  );

  Widget _addressSummary() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text("$name  |  $phone",
                  style: GoogleFonts.poppins(
                      color: themeProvider.currentTheme.primaryText, fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: _editAddressDialog,
              child: Text("Edit",
                  style: GoogleFonts.poppins(
                      color: themeProvider.currentTheme.accentColor,
                      fontWeight: FontWeight.w500)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(address.isNotEmpty ? address : "No address added",
            style: GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText, fontSize: 13)),
      ],
    );
  }

  Widget _paymentSummary(ThemeProvider themeProvider) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text("Payment: $selectedPayment",
          style: GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText, fontSize: 13)),
      TextButton(
        onPressed: _showPaymentBottomSheet,
        child: Text("Change",
            style: GoogleFonts.poppins(
                color: themeProvider.currentTheme.accentColor,
                fontWeight: FontWeight.w500)),
      ),
    ],
  );

  Widget _summary(double total, double shipping, ThemeProvider themeProvider) => Column(
    children: [
      _checkoutDetail("Subtotal", totalPrice, themeProvider),
      _checkoutDetail("Shipping", shipping, themeProvider),
      Divider(color: themeProvider.currentTheme.secondaryText.withOpacity(0.3), thickness: 1, height: 25),
      _checkoutDetail("Total", total, themeProvider, isTotal: true),
    ],
  );

  Widget _inputField(String label, TextEditingController controller, ThemeProvider themeProvider,
      {int maxLines = 1, TextInputType keyboard = TextInputType.text}) =>
      TextField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: GoogleFonts.poppins(color: themeProvider.currentTheme.primaryText),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: themeProvider.currentTheme.secondaryText),
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: themeProvider.currentTheme.accentColor.withOpacity(0.5), width: 0.8),
          ),
          focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: themeProvider.currentTheme.accentColor, width: 1)),
        ),
      );

  Widget _checkoutDetail(String title, double value, ThemeProvider themeProvider, {bool isTotal = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: GoogleFonts.poppins(
                    color: themeProvider.currentTheme.primaryText,
                    fontSize: isTotal ? 17 : 14,
                    fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400)),
            Text("Rs. ${value.toStringAsFixed(0)}",
                style: GoogleFonts.poppins(
                    color: isTotal ? themeProvider.currentTheme.accentColor : themeProvider.currentTheme.secondaryText,
                    fontSize: isTotal ? 17 : 14,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );

  Widget _gradientButton(String label, VoidCallback? onTap, ThemeProvider themeProvider) => SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        padding: EdgeInsets.zero,
      ),
      onPressed: onTap,
      child: Ink(
        decoration: BoxDecoration(
          gradient: themeProvider.buttonGradient,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: themeProvider.currentTheme.accentColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(label,
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15)),
        ),
      ),
    ),
  );
}