// orders_screen.dart
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'order_tracking_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:path/path.dart' as p;
import '/core/theme/theme_provider.dart';

// <-- IMPORTANT: change this path to match where your ProductDetailScreen is located.
import 'home/product_detail_screen.dart';

/// Orders screen: All / Track / Reviews
class OrdersScreen extends StatefulWidget {
  final String? initialOrderId;
  const OrdersScreen({super.key, this.initialOrderId});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSub;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _orders = [];
  bool _loading = true;
  String? _uid;
  String? _displayName;
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (widget.initialOrderId != null) _tabController.index = 0;

    FirebaseAuth.instance.authStateChanges().listen((user) {
      _ordersSub?.cancel();
      _orders = [];
      _uid = user?.uid;
      _displayName = user?.displayName;
      if (user != null) {
        _subscribeToOrders(user.uid);
      } else {
        setState(() => _loading = false);
      }
    });
  }

  void _subscribeToOrders(String uid) {
    setState(() {
      _loading = true;
    });
    final stream = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();

    _ordersSub = stream.listen((snapshot) async {
      if (snapshot.docs.isNotEmpty) {
        setState(() {
          _orders = snapshot.docs;
          _loading = false;
        });
      } else {
        final fallback = await _findOrdersByAnyField(uid, _displayName);
        setState(() {
          _orders = fallback;
          _loading = false;
        });
      }
    }, onError: (err) async {
      final fallback = await _findOrdersByAnyField(uid, _displayName);
      setState(() {
        _orders = fallback;
        _loading = false;
      });
    });
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _findOrdersByAnyField(String uid, String? displayName) async {
    final firestore = FirebaseFirestore.instance;
    final queries = [
      firestore.collection('orders').where('userId', isEqualTo: uid).get(),
      firestore.collection('orders').where('uid', isEqualTo: uid).get(),
      firestore.collection('orders').where('userID', isEqualTo: uid).get(),
    ];
    if (displayName != null && displayName.trim().isNotEmpty) {
      queries.add(firestore.collection('orders').where('userName', isEqualTo: displayName).get());
    }

    final responses = await Future.wait(queries);
    final results = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    for (final r in responses) {
      if (r.docs.isNotEmpty) results.addAll(r.docs);
    }

    final unique = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final d in results) unique[d.id] = d;
    final list = unique.values.toList();

    list.sort((a, b) {
      final aTs = (a.data()['createdAt'] as Timestamp?)?.toDate();
      final bTs = (b.data()['createdAt'] as Timestamp?)?.toDate();
      if (aTs == null && bTs == null) return 0;
      if (aTs == null) return 1;
      if (bTs == null) return -1;
      return bTs.compareTo(aTs);
    });

    return list;
  }

  @override
  void dispose() {
    _ordersSub?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    return "${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2,'0')}-${dt.day.toString().padLeft(2,'0')} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
  }

  String _resolveOrderStatus(Map<String, dynamic> data) {
    final top = (data['status'] ?? '').toString().trim();
    if (top.isNotEmpty) return top;
    final history = data['history'] as List<dynamic>?;
    if (history != null && history.isNotEmpty) {
      try {
        final last = history.last as Map<dynamic, dynamic>;
        return (last['status'] ?? '').toString();
      } catch (e) {
        return '';
      }
    }
    return '';
  }

  String _friendlyStatusText(String status) {
    switch (status.toString().toLowerCase()) {
      case 'pending':
      case 'placed':
        return "Your order is being packed";
      case 'packed':
      case 'processing':
        return "Your order is being prepared for shipment";
      case 'shipped':
      case 'in transit':
        return "Your order is on the way";
      case 'out for delivery':
        return "Your order is out for delivery";
      case 'delivered':
        return "Delivered";
      case 'cancelled':
        return "Cancelled";
      default:
        if (status.trim().isEmpty) return "Status unknown";
        return status[0].toUpperCase() + status.substring(1);
    }
  }

  Widget _gradIcon(IconData icon, {double size = 18}) {
    final theme = Provider.of<ThemeProvider>(context, listen: false);
    return ShaderMask(
      shaderCallback: (bounds) => theme.accentGradient.createShader(bounds),
      child: Icon(icon, size: size, color: Colors.white),
    );
  }

  Widget _premiumCard({required Widget child}) {
    final theme = Provider.of<ThemeProvider>(context, listen: false);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: theme.cardDecoration(radius: 14),
      child: child,
    );
  }

  Future<String?> _resolveProductDocId(Map<String, dynamic> item) async {
    final pid = (item['id'] ?? '').toString().trim();
    if (pid.isNotEmpty) return pid;
    final name = (item['name'] ?? '').toString().trim();
    if (name.isEmpty) return null;
    final q = await FirebaseFirestore.instance.collection('products').where('name', isEqualTo: name).limit(1).get();
    if (q.docs.isNotEmpty) return q.docs.first.id;
    return null;
  }

  Widget _orderTileFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final theme = Provider.of<ThemeProvider>(context, listen: false);
    final data = doc.data();
    final items = (data['items'] as List<dynamic>?) ?? [];
    final statusRaw = _resolveOrderStatus(data);
    final status = statusRaw.isNotEmpty ? statusRaw : 'Unknown';
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final firstProd = items.isNotEmpty ? Map<String, dynamic>.from(items.first as Map) : null;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: doc.id)),
        );
      },
      onLongPress: () {
        if (!kDebugMode) return;
        _showDevUpdateStatusDialog(doc);
      },
      child: _premiumCard(
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: firstProd != null && (firstProd['image'] ?? '') != ''
                ? Image.network(
              firstProd['image'],
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.image_not_supported, color: theme.currentTheme.iconColor, size: 42),
            )
                : Container(
              width: 72,
              height: 72,
              color: Colors.white10,
              child: Icon(Icons.image, color: theme.currentTheme.iconColor),
            ),
          ),
          title: Text(
            firstProd != null ? (firstProd['name'] ?? 'Order') : 'Order',
            style: GoogleFonts.poppins(
              color: theme.currentTheme.primaryText,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Text(
                _friendlyStatusText(status),
                style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText),
              ),
              if (createdAt != null)
                Text(
                  "Placed: ${_formatDate(createdAt)}",
                  style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText.withOpacity(0.7), fontSize: 12),
                ),
              const SizedBox(height: 6),
              ...items.take(3).map((i) {
                final m = Map<String, dynamic>.from(i as Map);
                return Text(
                  "${m['name'] ?? 'Product'} x${m['quantity'] ?? 1}",
                  style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText.withOpacity(0.8), fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
              }),
            ],
          ),
          isThreeLine: true,
          trailing: SizedBox(
            width: 42,
            height: 42,
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: doc.id)),
                );
              },
              icon: _gradIcon(Icons.local_shipping_outlined, size: 20),
              tooltip: "Track order",
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addOrderStatusNotification(String orderId, String status) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String message;
    switch (status.toLowerCase()) {
      case 'pending':
        message = 'Your order has been placed successfully.';
        break;
      case 'packed':
        message = 'Your order is packed and ready for shipment.';
        break;
      case 'shipped':
      case 'out for delivery':
        message = 'Your order is on the way!';
        break;
      case 'delivered':
        message = 'Your order has been delivered. Don\'t forget to add a review!';
        break;
      case 'cancelled':
        message = 'Your order has been cancelled.';
        break;
      default:
        message = 'Your order status was updated to $status.';
    }

    // ✅ FIXED: Use the correct collection path matching notification_service.dart
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .add({
      'type': 'order',  // Changed from 'order_status' to 'order'
      'message': message,  // Changed from 'body' to 'message'
      'orderId': orderId,
      'productName': 'Order #${orderId.substring(0, 8)}',  // Added for display
      'targetScreen': 'orders',  // Added for navigation
      'timestamp': FieldValue.serverTimestamp(),  // Changed from 'createdAt' to 'timestamp'
      'read': false,  // Changed from 'isRead' to 'read'
    });
  }

  Future<void> _showDevUpdateStatusDialog(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    if (!kDebugMode) return;
    final statuses = ['pending', 'packed', 'shipped', 'out for delivery', 'delivered', 'cancelled'];
    String selected = 'delivered';
    final noteCtrl = TextEditingController();
    final locationCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text("Update Order Status (dev)", style: GoogleFonts.poppins()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selected,
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s, style: GoogleFonts.poppins()))).toList(),
                onChanged: (v) => selected = v ?? selected,
                decoration: InputDecoration(labelText: "Status", labelStyle: GoogleFonts.poppins()),
              ),
              const SizedBox(height: 8),
              TextField(controller: locationCtrl, decoration: InputDecoration(labelText: "Location (optional)", labelStyle: GoogleFonts.poppins())),
              const SizedBox(height: 8),
              TextField(controller: noteCtrl, decoration: InputDecoration(labelText: "Note (optional)", labelStyle: GoogleFonts.poppins())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  final orderRef = FirebaseFirestore.instance.collection('orders').doc(doc.id);
                  await orderRef.update({
                    'status': selected,
                    'history': FieldValue.arrayUnion([
                      {'status': selected, 'timestamp': Timestamp.now(), 'note': noteCtrl.text.trim(), 'location': locationCtrl.text.trim()}
                    ])
                  });

                  await _addOrderStatusNotification(doc.id, selected);

                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Order status updated to $selected"))
                  );
                  _doRefresh();

                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to update: $e")));
                }
              },
              child: Text("Update"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openReviewDialog(Map<String, dynamic> product, String productId, {QueryDocumentSnapshot<Map<String, dynamic>>? existingReview}) async {
    final changed = await showDialog(
        context: context,
        builder: (_) => ReviewDialog(
          product: product,
          productId: productId,
          existingReview: existingReview,
        )
    );
    if (changed == true) _doRefresh();
  }

  Future<void> _deleteReview(String productId, QueryDocumentSnapshot<Map<String, dynamic>> reviewDoc) async {
    final theme = Provider.of<ThemeProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Delete Review?", style: GoogleFonts.poppins()),
        content: Text("Are you sure you want to delete this review? This action cannot be undone.", style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text("Cancel", style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Delete", style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final firestore = FirebaseFirestore.instance;
      final productRef = firestore.collection('products').doc(productId);
      final reviewData = reviewDoc.data();
      final rating = reviewData['rating'] ?? 0;

      await firestore.runTransaction((txn) async {
        final productSnap = await txn.get(productRef);
        if (!productSnap.exists) return;

        final productMap = productSnap.data() as Map<String, dynamic>;
        final int prevSum = (productMap['ratingSum'] ?? 0) as int;
        final int prevCount = (productMap['ratingCount'] ?? 0) as int;
        final int prevScore = (productMap['ratingScore'] ?? 0) as int;

        final newSum = max(0, prevSum - rating);
        final newCount = max(0, prevCount - 1);
        final deltaScore = rating >= 3 ? -1 : 1;
        final newScore = prevScore + deltaScore;
        final newAvg = newCount == 0 ? 0.0 : (newSum / newCount);

        txn.delete(reviewDoc.reference);
        txn.update(productRef, {
          'ratingSum': newSum,
          'ratingCount': newCount,
          'ratingScore': newScore,
          'rating': newAvg,
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Review deleted successfully ✅"))
      );
      _doRefresh();
    } catch (e) {
      debugPrint("delete review error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete review: $e"))
      );
    }
  }

  Future<void> _doRefresh() async {
    if (_uid != null) {
      _ordersSub?.cancel();
      setState(() {
        _loading = true;
        _orders = [];
      });
      await Future.delayed(const Duration(milliseconds: 250));
      _subscribeToOrders(_uid!);
      await Future.delayed(const Duration(milliseconds: 600));
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _futureCheckAlreadyReviewed(Map<String, dynamic> p) async {
    final uid = _uid ?? '';
    final pid = (p['id'] ?? '').toString();
    if (pid.isNotEmpty) {
      return FirebaseFirestore.instance.collection('products').doc(pid).collection('reviews').where('userId', isEqualTo: uid).limit(1).get();
    } else {
      final name = (p['name'] ?? '').toString();
      if (name.isEmpty) return Future.value(FakeEmptyQuerySnapshot<Map<String, dynamic>>());
      final q = await FirebaseFirestore.instance.collection('products').where('name', isEqualTo: name).limit(1).get();
      if (q.docs.isEmpty) return Future.value(FakeEmptyQuerySnapshot<Map<String, dynamic>>());
      final foundId = q.docs.first.id;
      return FirebaseFirestore.instance.collection('products').doc(foundId).collection('reviews').where('userId', isEqualTo: uid).limit(1).get();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    final iconRow = (IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _gradIcon(icon),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.poppins(color: theme.currentTheme.primaryText))
        ]
    );

    return Container(
      decoration: theme.backgroundDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: ShaderMask(
            shaderCallback: (bounds) => theme.accentGradient.createShader(bounds),
            child: Text("My Orders", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: theme.currentTheme.accentColor,
            labelColor: theme.currentTheme.primaryText,
            unselectedLabelColor: theme.currentTheme.secondaryText,
            tabs: [
              Tab(child: iconRow(Icons.list, "All")),
              Tab(child: iconRow(Icons.local_shipping, "Track Order")),
              Tab(child: iconRow(Icons.reviews, "Reviews")),
            ],
          ),
        ),
        body: RefreshIndicator(
          key: _refreshKey,
          onRefresh: _doRefresh,
          color: theme.currentTheme.accentColor,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
            controller: _tabController,
            children: [
              // All orders
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: _orders.isEmpty
                    ? Center(child: Text("No orders yet.", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)))
                    : ListView.builder(itemCount: _orders.length, itemBuilder: (ctx, i) => _orderTileFromDoc(_orders[i])),
              ),

              // Track orders
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: () {
                  final active = _orders.where((d) {
                    final status = _resolveOrderStatus(d.data()).toString().toLowerCase();
                    return status != 'delivered' && status != 'cancelled';
                  }).toList();
                  if (active.isEmpty) return Center(child: Text("No active orders to track.", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)));
                  return ListView.builder(itemCount: active.length, itemBuilder: (ctx, i) => _orderTileFromDoc(active[i]));
                }(),
              ),

              // Reviews
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: () {
                  final productMaps = <String, Map<String, dynamic>>{};
                  for (final od in _orders) {
                    final status = _resolveOrderStatus(od.data()).toString().toLowerCase();
                    if (status != 'delivered') continue;
                    final items = (od.data()['items'] as List<dynamic>?) ?? [];
                    for (final it in items) {
                      final m = Map<String, dynamic>.from(it as Map);
                      final pid = (m['id'] ?? '').toString();
                      if (pid.isEmpty) {
                        final name = (m['name'] ?? '').toString();
                        if (name.isEmpty) continue;
                        final key = 'name::$name';
                        productMaps.putIfAbsent(key, () => {
                          'id': pid,
                          'name': m['name'] ?? '',
                          'image': m['image'] ?? '',
                          'price': m['price'] ?? 0,
                          'byName': true,
                        });
                      } else {
                        productMaps.putIfAbsent(pid, () => {
                          'id': pid,
                          'name': m['name'] ?? '',
                          'image': m['image'] ?? '',
                          'price': m['price'] ?? 0,
                          'byName': false,
                        });
                      }
                    }
                  }

                  if (productMaps.isEmpty) return Center(child: Text("No delivered products available for review yet.", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)));

                  final products = productMaps.values.toList();
                  return Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: theme.currentTheme.secondaryText.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12)
                        ),
                        child: Row(
                            children: [
                              Icon(Icons.star_border, color: theme.currentTheme.accentColor),
                              const SizedBox(width: 8),
                              Expanded(child: Text("Reviews — tap a product to add/edit/view your review", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)))
                            ]
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          itemCount: products.length,
                          separatorBuilder: (_, __) => Divider(color: theme.currentTheme.secondaryText.withOpacity(0.2)),
                          itemBuilder: (ctx, i) {
                            final p = products[i];
                            return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
                              future: _futureCheckAlreadyReviewed(p),
                              builder: (context, snap) {
                                final alreadyReviewed = snap.hasData && (snap.data?.docs.isNotEmpty ?? false);
                                final reviewDoc = alreadyReviewed ? snap.data!.docs.first : null;

                                return GestureDetector(
                                  onTap: () async {
                                    String? pid = (p['id'] ?? '').toString();
                                    if (pid.isEmpty) {
                                      final q = await FirebaseFirestore.instance.collection('products').where('name', isEqualTo: p['name']).limit(1).get();
                                      if (q.docs.isNotEmpty) pid = q.docs.first.id;
                                    }
                                    if (pid == null || pid.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Product record not found — cannot review.")));
                                      return;
                                    }

                                    // Now pid is guaranteed to be non-null and non-empty
                                    final productId = pid; // Create a non-nullable copy

                                    if (alreadyReviewed) {
                                      showDialog(
                                          context: context,
                                          builder: (_) => ReviewDetailDialog(
                                            reviewDoc: reviewDoc!,
                                            productId: productId,
                                            onEdit: () async {
                                              Navigator.pop(context);
                                              await _openReviewDialog(p, productId, existingReview: reviewDoc);
                                            },
                                            onDelete: () async {
                                              Navigator.pop(context);
                                              await _deleteReview(productId, reviewDoc);
                                            },
                                          )
                                      );
                                      return;
                                    }

                                    await _openReviewDialog(p, productId);
                                  },
                                  child: _premiumCard(
                                    child: ListTile(
                                      leading: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: p['image'] != null && p['image'] != ''
                                            ? Image.network(p['image'], width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(Icons.image_not_supported, color: theme.currentTheme.iconColor))
                                            : Icon(Icons.image, color: theme.currentTheme.iconColor, size: 38),
                                      ),
                                      title: Text(p['name'] ?? 'Product', style: GoogleFonts.poppins(color: theme.currentTheme.primaryText, fontWeight: FontWeight.w700)),
                                      subtitle: Text("Rs. ${p['price']}", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)),
                                      trailing: SizedBox(
                                        width: 120,
                                        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                                          _gradIcon(alreadyReviewed ? Icons.check_circle : Icons.edit),
                                          const SizedBox(width: 8),
                                          Flexible(child: Text(alreadyReviewed ? "Reviewed" : "Tap to review", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText, fontSize: 12))),
                                        ]),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FakeEmptyQuerySnapshot<T> implements QuerySnapshot<T> {
  @override
  final List<QueryDocumentSnapshot<T>> docs = const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class ReviewDialog extends StatefulWidget {
  final Map<String, dynamic> product;
  final String productId;
  final QueryDocumentSnapshot<Map<String, dynamic>>? existingReview;

  const ReviewDialog({
    super.key,
    required this.product,
    required this.productId,
    this.existingReview,
  });

  @override
  State<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
  final _textController = TextEditingController();
  int _rating = 0;
  List<XFile> _pickedImages = [];
  List<String> _existingImageUrls = [];
  bool _isSubmitting = false;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.existingReview != null) {
      final data = widget.existingReview!.data();
      _rating = data['rating'] ?? 0;
      _textController.text = data['text'] ?? '';
      _existingImageUrls = List<String>.from(data['images'] ?? []);
    }
  }

  Future<void> _pickImages() async {
    try {
      final images = await _picker.pickMultiImage();
      if (images != null) {
        setState(() => _pickedImages = images);
      }
    } catch (e) {
      debugPrint("image pick error: $e");
    }
  }

  Future<List<String>> _uploadImages(List<XFile> pickedImages) async {
    final List<String> imageUrls = [];

    try {
      for (final image in pickedImages) {
        // 🟣 Cloudinary upload endpoint
        const cloudName = 'drejyszit';
        const uploadPreset = 'buyfly_unsigned';
        final uploadUrl = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

        final request = http.MultipartRequest('POST', uploadUrl)
          ..fields['upload_preset'] = uploadPreset
          ..files.add(await http.MultipartFile.fromPath('file', image.path));

        final response = await request.send();
        final resBody = await http.Response.fromStream(response);
        final data = jsonDecode(resBody.body);

        if (response.statusCode == 200 && data['secure_url'] != null) {
          imageUrls.add(data['secure_url']);
        } else {
          debugPrint('Cloudinary upload failed: ${data['error'] ?? data}');
        }
      }
    } catch (e) {
      debugPrint('Error uploading to Cloudinary: $e');
    }

    return imageUrls;
  }

  Future<void> _submitReview() async {
    if (_isSubmitting) return;

    if (_rating <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a rating (1-5 stars).")));
      return;
    }

    setState(() => _isSubmitting = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login required to submit review")));
      setState(() => _isSubmitting = false);
      return;
    }

    final firestore = FirebaseFirestore.instance;
    final productRef = firestore.collection('products').doc(widget.productId);
    final isEditing = widget.existingReview != null;

    try {
      List<String> finalImageUrls = List<String>.from(_existingImageUrls);

      // Upload new images if any
      if (_pickedImages.isNotEmpty) {
        final newUrls = await _uploadImages(_pickedImages);
        finalImageUrls.addAll(newUrls);
      }

      final reviewData = {
        'productId': widget.productId,
        'productName': widget.product['name'] ?? '',
        'userId': user.uid,
        'userName': user.displayName ?? '',
        'rating': _rating,
        'text': _textController.text.trim(),
        'images': finalImageUrls,
        'createdAt': isEditing ? widget.existingReview!.data()['createdAt'] : Timestamp.now(),
        'updatedAt': Timestamp.now(),
      };

      if (isEditing) {
        // Update existing review
        final oldRating = widget.existingReview!.data()['rating'] ?? 0;

        await firestore.runTransaction((txn) async {
          final productSnap = await txn.get(productRef);
          final productMap = productSnap.exists ? productSnap.data() as Map<String, dynamic> : <String, dynamic>{};

          final int prevSum = (productMap['ratingSum'] ?? 0) as int;
          final int prevCount = (productMap['ratingCount'] ?? 0) as int;
          final int prevScore = (productMap['ratingScore'] ?? 0) as int;

          // Remove old rating and add new rating
          final newSum = prevSum - oldRating + _rating;
          final newAvg = prevCount == 0 ? 0.0 : (newSum / prevCount);

          // Update score based on rating change
          int scoreChange = 0;
          if (oldRating >= 3 && _rating < 3) {
            scoreChange = -2; // Was positive, now negative
          } else if (oldRating < 3 && _rating >= 3) {
            scoreChange = 2; // Was negative, now positive
          }
          final newScore = prevScore + scoreChange;

          txn.update(widget.existingReview!.reference, reviewData);
          txn.update(productRef, {
            'ratingSum': newSum,
            'ratingScore': newScore,
            'rating': newAvg,
          });
        });

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Review updated ✅")));
      } else {
        // Create new review
        final reviewRef = productRef.collection('reviews').doc();

        await firestore.runTransaction((txn) async {
          final productSnap = await txn.get(productRef);
          final productMap = productSnap.exists ? productSnap.data() as Map<String, dynamic> : <String, dynamic>{};
          final int prevSum = (productMap['ratingSum'] ?? 0) as int;
          final int prevCount = (productMap['ratingCount'] ?? 0) as int;
          final int prevScore = (productMap['ratingScore'] ?? 0) as int;

          final newSum = prevSum + _rating;
          final newCount = prevCount + 1;
          final deltaScore = _rating >= 3 ? 1 : -1;
          final newScore = prevScore + deltaScore;
          final newAvg = newCount == 0 ? 0.0 : (newSum / newCount);

          txn.set(reviewRef, reviewData);
          txn.update(productRef, {
            'ratingSum': newSum,
            'ratingCount': newCount,
            'ratingScore': newScore,
            'rating': newAvg,
          });
        });

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Review submitted ✅")));
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint("review submit error: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to ${isEditing ? 'update' : 'submit'} review: $e")));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    final maxH = min(MediaQuery.of(context).size.height * 0.85, 820.0);
    final isEditing = widget.existingReview != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH, maxWidth: 720),
        child: Container(
          decoration: BoxDecoration(
            gradient: theme.cardGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.currentTheme.secondaryText.withOpacity(0.2)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 24, offset: const Offset(0, 12))],
          ),
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  gradient: theme.cardGradient,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: widget.product['image'] != null && (widget.product['image'] as String).isNotEmpty
                          ? Image.network(widget.product['image'], width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width:56,height:56,color:Colors.white12,child:Icon(Icons.image_not_supported,color:theme.currentTheme.iconColor)))
                          : Container(width:56,height:56,color:Colors.white12,child:Icon(Icons.image,color:theme.currentTheme.iconColor)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text("${isEditing ? 'Edit' : 'Review'} ${widget.product['name'] ?? 'Product'}", style: GoogleFonts.poppins(color: theme.currentTheme.primaryText, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(isEditing ? "Update your review" : "Share your experience — help others choose", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText, fontSize: 12)),
                      ]),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: theme.currentTheme.iconColor),
                    )
                  ],
                ),
              ),

              // Body
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _textController,
                          maxLines: 5,
                          style: GoogleFonts.poppins(color: theme.currentTheme.primaryText),
                          decoration: InputDecoration(
                            hintText: "Write your experience... (what you liked, disliked, tips)",
                            hintStyle: GoogleFonts.poppins(color: theme.currentTheme.secondaryText),
                            filled: true,
                            fillColor: theme.currentTheme.secondaryText.withOpacity(0.05),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 14),

                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Text("Rating:", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)),
                              const SizedBox(width: 8),
                              for (int i = 1; i <= 5; i++)
                                GestureDetector(
                                  onTap: () => setState(() => _rating = i),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                    child: Icon(
                                      i <= _rating ? Icons.star : Icons.star_border,
                                      color: theme.currentTheme.accentColor,
                                      size: 28,
                                    ),
                                  ),
                                ),
                            ]),

                            Container(
                              decoration: BoxDecoration(
                                gradient: theme.buttonGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: _pickImages,
                                icon: const Icon(Icons.image, size: 18),
                                label: Text("Add images", style: GoogleFonts.poppins(fontSize: 13)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),

                            if (_pickedImages.isNotEmpty || _existingImageUrls.isNotEmpty)
                              Chip(
                                backgroundColor: theme.currentTheme.secondaryText.withOpacity(0.2),
                                label: Text("${_pickedImages.length + _existingImageUrls.length} image(s)", style: GoogleFonts.poppins(color: theme.currentTheme.primaryText, fontSize: 13)),
                              ),
                          ],
                        ),

                        if (_existingImageUrls.isNotEmpty || _pickedImages.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 90,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                // Existing images
                                ..._existingImageUrls.asMap().entries.map((entry) {
                                  final idx = entry.key;
                                  final url = entry.value;
                                  return Padding(
                                    padding: const EdgeInsets.all(6.0),
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.network(url, width: 90, height: 90, fit: BoxFit.cover),
                                        ),
                                        Positioned(
                                          right: -8,
                                          top: -8,
                                          child: IconButton(
                                            icon: Icon(Icons.close, size: 18, color: theme.currentTheme.primaryText),
                                            onPressed: () {
                                              setState(() {
                                                _existingImageUrls.removeAt(idx);
                                              });
                                            },
                                          ),
                                        )
                                      ],
                                    ),
                                  );
                                }),
                                // New picked images
                                ..._pickedImages.asMap().entries.map((entry) {
                                  final idx = entry.key;
                                  final x = entry.value;
                                  return Padding(
                                    padding: const EdgeInsets.all(6.0),
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.file(File(x.path), width: 90, height: 90, fit: BoxFit.cover),
                                        ),
                                        Positioned(
                                          right: -8,
                                          top: -8,
                                          child: IconButton(
                                            icon: Icon(Icons.close, size: 18, color: theme.currentTheme.primaryText),
                                            onPressed: () {
                                              setState(() {
                                                _pickedImages.removeAt(idx);
                                              });
                                            },
                                          ),
                                        )
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 18),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submitReview,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: theme.buttonGradient,
                                borderRadius: const BorderRadius.all(Radius.circular(12)),
                                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                              ),
                              child: Container(
                                alignment: Alignment.center,
                                child: Text(
                                    _isSubmitting
                                        ? (isEditing ? "Updating..." : "Submitting...")
                                        : (isEditing ? "Update Review" : "Submit Review"),
                                    style: GoogleFonts.poppins(color: Colors.black87, fontWeight: FontWeight.w700)
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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

class ReviewDetailDialog extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> reviewDoc;
  final String productId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ReviewDetailDialog({
    super.key,
    required this.reviewDoc,
    required this.productId,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    final data = reviewDoc.data();

    return Dialog(
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: theme.cardDecoration(),
        padding: const EdgeInsets.all(16.0),
        width: 520,
        child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      "Your Review",
                      style: GoogleFonts.poppins(
                        color: theme.currentTheme.primaryText,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      )
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: onEdit,
                        icon: Icon(Icons.edit, color: theme.currentTheme.accentColor),
                        tooltip: "Edit review",
                      ),
                      IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text("Delete Review?", style: GoogleFonts.poppins()),
                              content: Text(
                                "Are you sure you want to delete this review? This action cannot be undone.",
                                style: GoogleFonts.poppins(),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text("Cancel", style: GoogleFonts.poppins()),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    onDelete();
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  child: Text("Delete", style: GoogleFonts.poppins()),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: Icon(Icons.delete, color: Colors.red),
                        tooltip: "Delete review",
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (int i = 1; i <= 5; i++)
                    Icon(
                      i <= (data['rating'] ?? 0) ? Icons.star : Icons.star_border,
                      color: theme.currentTheme.accentColor,
                      size: 24,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    "${data['rating'] ?? 0}/5",
                    style: GoogleFonts.poppins(
                      color: theme.currentTheme.secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if ((data['text'] ?? '').toString().isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.currentTheme.secondaryText.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    data['text'] ?? '',
                    style: GoogleFonts.poppins(color: theme.currentTheme.primaryText),
                  ),
                ),
              if ((data['images'] as List<dynamic>?)?.isNotEmpty ?? false) ...[
                const SizedBox(height: 12),
                SizedBox(
                    height: 90,
                    child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: (data['images'] as List).map((url) =>
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  url,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                        ).toList()
                    )
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Close", style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit, size: 18),
                    label: Text("Edit Review", style: GoogleFonts.poppins()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.currentTheme.accentColor,
                      foregroundColor: Colors.black87,
                    ),
                  ),
                ],
              ),
            ]
        ),
      ),
    );
  }
}