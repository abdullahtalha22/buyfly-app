// topbar.dart - FIXED VERSION WITH PROPER NULL CHECKS
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TopBar extends StatefulWidget {
  const TopBar({super.key});

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> {
  String _currentTime = '';
  int _unreadNotifications = 0;
  List<Map<String, dynamic>> _notifications = [];
  Map<String, dynamic>? _adminData;
  bool _isLoadingAdmin = true;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _loadAdminData();
    _listenToNotifications();
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateFormat('MMM dd, HH:mm').format(DateTime.now());
      });
      Future.delayed(const Duration(seconds: 1), _updateTime);
    }
  }

  Future<void> _loadAdminData() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        // Try to get admin data from admins collection
        final adminDoc = await FirebaseFirestore.instance
            .collection('admins')
            .doc('admin1')
            .get();

        if (adminDoc.exists && mounted) {
          setState(() {
            _adminData = adminDoc.data();
            _isLoadingAdmin = false;
          });
          print('Admin data loaded: ${_adminData?['name']}');
        } else {
          print('Admin document does not exist');
          if (mounted) {
            setState(() => _isLoadingAdmin = false);
          }
        }
      }
    } catch (e) {
      print('Error loading admin data: $e');
      if (mounted) {
        setState(() => _isLoadingAdmin = false);
      }
    }
  }

  void _listenToNotifications() {
    final now = DateTime.now().subtract(const Duration(hours: 24));
    final cutoffTimestamp = Timestamp.fromDate(now);

    // Listen to new orders
    FirebaseFirestore.instance
        .collection('orders')
        .where('createdAt', isGreaterThan: cutoffTimestamp)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      List<Map<String, dynamic>> orderNotifications = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        orderNotifications.add({
          'type': 'order',
          'icon': Icons.shopping_cart,
          'color': Colors.blue,
          'title': 'New Order',
          'message': 'Order from ${data['userName'] ?? 'Unknown'} - Rs${data['totalAmount'] ?? 0}',
          'time': data['createdAt'],
          'orderId': doc.id,
        });
      }

      if (mounted) {
        setState(() {
          _notifications.removeWhere((n) => n['type'] == 'order');
          _notifications.addAll(orderNotifications);
          _sortAndLimitNotifications();
        });
      }
    });

    // Listen to new reviews
    FirebaseFirestore.instance
        .collection('products')
        .snapshots()
        .listen((productsSnapshot) async {
      List<Map<String, dynamic>> reviewNotifications = [];

      for (var productDoc in productsSnapshot.docs) {
        try {
          final reviewsSnapshot = await FirebaseFirestore.instance
              .collection('products')
              .doc(productDoc.id)
              .collection('reviews')
              .where('createdAt', isGreaterThan: cutoffTimestamp)
              .orderBy('createdAt', descending: true)
              .get();

          for (var reviewDoc in reviewsSnapshot.docs) {
            final data = reviewDoc.data();
            final rating = data['rating'] ?? 0;
            reviewNotifications.add({
              'type': 'review',
              'icon': Icons.rate_review,
              'color': Colors.orange,
              'title': 'New Review',
              'message': '${data['userName'] ?? 'Unknown'} gave ${rating}★ to ${data['productName'] ?? 'a product'}',
              'time': data['createdAt'],
              'reviewId': reviewDoc.id,
              'productId': productDoc.id,
            });
          }
        } catch (e) {
          print('Error fetching reviews for product ${productDoc.id}: $e');
        }
      }

      if (mounted) {
        setState(() {
          _notifications.removeWhere((n) => n['type'] == 'review');
          _notifications.addAll(reviewNotifications);
          _sortAndLimitNotifications();
        });
      }
    });

    // Listen to new users
    FirebaseFirestore.instance
        .collection('users')
        .snapshots()
        .listen((snapshot) {
      List<Map<String, dynamic>> userNotifications = [];

      final recentUsers = snapshot.docs.take(10);

      for (var doc in recentUsers) {
        final data = doc.data();
        userNotifications.add({
          'type': 'user',
          'icon': Icons.person_add,
          'color': Colors.green,
          'title': 'New User',
          'message': '${data['name'] ?? 'Unknown'} joined the platform',
          'time': Timestamp.now(),
          'userId': doc.id,
          'email': data['email'] ?? '',
        });
      }

      if (mounted) {
        setState(() {
          _notifications.removeWhere((n) => n['type'] == 'user');
          _notifications.addAll(userNotifications);
          _sortAndLimitNotifications();
        });
      }
    });
  }

  void _sortAndLimitNotifications() {
    _notifications.sort((a, b) {
      final aTime = a['time'] as Timestamp?;
      final bTime = b['time'] as Timestamp?;
      if (aTime == null || bTime == null) return 0;
      return bTime.compareTo(aTime);
    });

    if (_notifications.length > 50) {
      _notifications = _notifications.sublist(0, 50);
    }

    _unreadNotifications = _notifications.length;
  }

  void _showNotificationsPanel() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 450,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1a1a2e),
                Color(0xFF0f0f1e),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1.5),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.withOpacity(0.18),
                      Colors.purple.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber, Colors.amber.shade700],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.notifications, color: Colors.black, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Notifications',
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_notifications.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _notifications.clear();
                            _unreadNotifications = 0;
                          });
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Clear All',
                          style: GoogleFonts.poppins(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white70),
                      splashRadius: 22,
                    ),
                  ],
                ),
              ),

              // Notifications List
              Expanded(
                child: _notifications.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_off_outlined,
                        size: 64,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notifications',
                        style: GoogleFonts.poppins(
                          color: Colors.white60,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _notifications.length,
                  itemBuilder: (context, index) {
                    final notification = _notifications[index];
                    final time = notification['time'] as Timestamp?;
                    final timeAgo = time != null
                        ? _getTimeAgo(time.toDate())
                        : 'Just now';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (notification['color'] as Color).withOpacity(0.3),
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: (notification['color'] as Color).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    notification['icon'] as IconData,
                                    color: notification['color'] as Color,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notification['title'] as String,
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notification['message'] as String,
                                        style: GoogleFonts.poppins(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        timeAgo,
                                        style: GoogleFonts.robotoMono(
                                          color: Colors.white54,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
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
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(dateTime);
    }
  }

  void _showAdminProfile() {
    if (_adminData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Admin data not available. Please check Firestore at /admins/admin1',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 450,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1a1a2e),
                Color(0xFF0f0f1e),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1.5),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.withOpacity(0.18),
                      Colors.purple.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber, Colors.amber.shade700],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.admin_panel_settings, color: Colors.black, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Admin Profile',
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white70),
                      splashRadius: 22,
                    ),
                  ],
                ),
              ),

              // Profile Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Admin Avatar
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.amber, Colors.amber.shade700],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            (_adminData!['name'] ?? 'A')[0].toUpperCase(),
                            style: GoogleFonts.orbitron(
                              color: Colors.black,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Admin Info Cards
                      _buildAdminInfoCard(
                        icon: Icons.person,
                        label: 'Name',
                        value: _adminData!['name'] ?? 'N/A',
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 12),

                      _buildAdminInfoCard(
                        icon: Icons.email,
                        label: 'Email',
                        value: _adminData!['email'] ?? 'N/A',
                        color: Colors.purple,
                      ),
                      const SizedBox(height: 12),

                      _buildAdminInfoCard(
                        icon: Icons.shield,
                        label: 'Role',
                        value: _adminData!['role'] ?? 'N/A',
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 12),

                      if (_adminData!['createdAt'] != null)
                        _buildAdminInfoCard(
                          icon: Icons.calendar_today,
                          label: 'Joined',
                          value: DateFormat('MMM dd, yyyy').format(
                            (_adminData!['createdAt'] as Timestamp).toDate(),
                          ),
                          color: Colors.green,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.amber.withOpacity(0.3)),
        ),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: Colors.amber, size: 20),
            const SizedBox(width: 10),
            Text(
              'Confirm Logout',
              style: GoogleFonts.orbitron(color: Colors.amber, fontSize: 16),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Logout', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFF1a1a2e),
            const Color(0xFF16213e).withOpacity(0.95),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: Colors.amber.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left - Time
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.withOpacity(0.2), Colors.amber.withOpacity(0.1)],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_rounded, color: Colors.amber, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    _currentTime,
                    style: GoogleFonts.robotoMono(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Right - Actions
            Row(
              children: [
                // Notifications
                _buildIconButton(
                  icon: Icons.notifications_rounded,
                  onTap: _showNotificationsPanel,
                  hasBadge: _unreadNotifications > 0,
                  badgeCount: _unreadNotifications,
                ),
                const SizedBox(width: 12),

                // Admin Profile (clickable)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _showAdminProfile,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber.withOpacity(0.2), Colors.amber.withOpacity(0.1)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.amber, Colors.amber.shade700]),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                _isLoadingAdmin
                                    ? '...'
                                    : (_adminData != null && _adminData!['name'] != null && _adminData!['name'].toString().isNotEmpty
                                    ? _adminData!['name'][0].toUpperCase()
                                    : 'A'),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          if (MediaQuery.of(context).size.width > 400) ...[
                            const SizedBox(width: 8),
                            Text(
                              _isLoadingAdmin
                                  ? 'Loading...'
                                  : (_adminData != null && _adminData!['name'] != null
                                  ? _adminData!['name']
                                  : 'Admin'),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Logout Button
                Container(
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red, Colors.red.shade700],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _showLogoutDialog,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.logout_rounded, color: Colors.white, size: 16),
                            if (MediaQuery.of(context).size.width > 500) ...[
                              const SizedBox(width: 6),
                              Text(
                                'Logout',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    bool hasBadge = false,
    int badgeCount = 0,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: Colors.white70, size: 18),
              if (hasBadge && badgeCount > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(
                      minWidth: 14,
                      minHeight: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.6),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        badgeCount > 99 ? '99+' : badgeCount.toString(),
                        style: GoogleFonts.robotoMono(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}