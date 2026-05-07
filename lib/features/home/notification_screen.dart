// notification_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '/core/theme/theme_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> _markAllAsRead() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final unread = await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .get();

    for (var doc in unread.docs) {
      doc.reference.update({'read': true});
    }
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    final type = data['type'];
    if (type == 'cart') {
      Navigator.pushNamed(context, '/cart');
    } else if (type == 'favorite') {
      Navigator.pushNamed(context, '/favorites');
    } else if (type == 'order') {
      Navigator.pushNamed(context, '/orders');
    }
  }

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'cart':
        return Icons.shopping_cart;
      case 'favorite':
        return Icons.favorite;
      case 'order':
        return Icons.local_shipping;
      default:
        return Icons.notifications;
    }
  }

  String _getNotificationTitle(String? type) {
    switch (type) {
      case 'cart':
        return 'Item Added to Cart';
      case 'favorite':
        return 'Added to Favorites';
      case 'order':
        return 'Order Placed Successfully';
      default:
        return 'New Notification';
    }
  }

  Widget _buildGradientIcon(String type, ThemeProvider themeProvider) {
    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: ShaderMask(
          shaderCallback: (bounds) => themeProvider.accentGradient
              .createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
          child: Icon(
            _getNotificationIcon(type),
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;

    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return _buildScaffold(
        themeProvider: themeProvider,
        child: Center(
          child: Text(
            "Please sign in to view notifications",
            style: TextStyle(color: theme.secondaryText, fontSize: 16),
          ),
        ),
      );
    }

    return _buildScaffold(
      themeProvider: themeProvider,
      child: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('users')
            .doc(uid)
            .collection('notifications')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: theme.accentColor),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No notifications yet 📭",
                style: GoogleFonts.poppins(color: theme.secondaryText, fontSize: 16),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final type = data['type'] ?? 'general';
              final message = data['message'] ?? '';
              final imageUrl = data['imageUrl'] ?? '';
              final productName = data['productName'] ?? '';
              final timestamp = data['timestamp'] as Timestamp?;
              final read = data['read'] == true;

              final date = timestamp != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                  timestamp.millisecondsSinceEpoch)
                  : DateTime.now();
              final formattedTime =
                  "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";

              return Dismissible(
                key: ValueKey(docs[index].id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: themeProvider.buttonGradient,
                  ),
                  child: const Icon(Icons.delete, color: Colors.white, size: 28),
                ),
                onDismissed: (_) async {
                  await docs[index].reference.delete();
                },
                child: GestureDetector(
                  onTap: () {
                    docs[index].reference.update({'read': true});
                    _handleNotificationTap(data);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: themeProvider.cardGradient,
                      border: read
                          ? null
                          : Border.all(
                        width: 2.5,
                        color: Colors.transparent,
                      ),
                      boxShadow: [
                        if (!read)
                          BoxShadow(
                            color: theme.accentColor.withOpacity(0.45),
                            spreadRadius: 2,
                            blurRadius: 14,
                            offset: const Offset(0, 0),
                          ),
                        if (!read)
                          BoxShadow(
                            color: theme.accentGradient[1].withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 12,
                            offset: const Offset(0, 0),
                          ),
                        BoxShadow(
                          color: theme.accentColor.withOpacity(0.15),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Product Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: imageUrl.isNotEmpty
                              ? Image.network(
                            imageUrl,
                            width: 65,
                            height: 65,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildGradientIcon(type, themeProvider),
                          )
                              : _buildGradientIcon(type, themeProvider),
                        ),

                        const SizedBox(width: 14),

                        // Product Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) =>
                                    themeProvider.accentGradient.createShader(bounds),
                                child: Text(
                                  productName.isNotEmpty
                                      ? productName
                                      : _getNotificationTitle(type),
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                message,
                                style: GoogleFonts.poppins(
                                  color: theme.secondaryText,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formattedTime,
                                style: GoogleFonts.poppins(
                                  color: theme.secondaryText.withOpacity(0.5),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (!read)
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: theme.accentColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Scaffold _buildScaffold({
    required ThemeProvider themeProvider,
    required Widget child,
  }) {
    final theme = themeProvider.currentTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: theme.iconColor),
        title: ShaderMask(
          shaderCallback: (bounds) =>
              themeProvider.accentGradient.createShader(bounds),
          child: Text(
            "Notifications",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: Text(
              "Mark All Read",
              style: GoogleFonts.poppins(
                color: theme.accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.only(top: kToolbarHeight + 20),
        decoration: themeProvider.backgroundDecoration,
        child: child,
      ),
    );
  }
}