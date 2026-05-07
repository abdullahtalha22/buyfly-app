import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '/core/theme/theme_provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen>
    with TickerProviderStateMixin {
  late AnimationController _shimmerController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _shimmerController =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    _pulseController =
    AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _fetchOrder() {
    return FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .get();
  }

  String _friendlyStatusText(String status) {
    switch (status.toLowerCase()) {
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
        return "Delivered successfully";
      case 'cancelled':
        return "Order cancelled";
      default:
        return status.isEmpty ? "Status unknown" : status;
    }
  }

  Map<String, dynamic> _statusMeta(String s, ThemeProvider theme) {
    final low = s.toLowerCase();
    if (low.contains('cancel')) {
      return {
        'icon': Icons.cancel,
        'gradient': [Colors.redAccent, Colors.deepOrange]
      };
    }
    if (low.contains('deliver')) {
      return {
        'icon': Icons.check_circle,
        'gradient': theme.currentTheme.accentGradient
      };
    }
    if (low.contains('out for')) {
      return {
        'icon': Icons.delivery_dining,
        'gradient': theme.currentTheme.accentGradient
      };
    }
    if (low.contains('ship') || low.contains('transit')) {
      return {
        'icon': Icons.local_shipping,
        'gradient': theme.currentTheme.accentGradient
      };
    }
    if (low.contains('packed') || low.contains('processing')) {
      return {
        'icon': Icons.inventory_2,
        'gradient': theme.currentTheme.buttonGradient
      };
    }
    if (low.contains('pending') || low.contains('placed')) {
      return {
        'icon': Icons.hourglass_top,
        'gradient': [Colors.grey, Colors.blueGrey]
      };
    }
    return {'icon': Icons.adjust, 'gradient': [theme.currentTheme.secondaryText, theme.currentTheme.secondaryText.withOpacity(0.7)]};
  }

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '';
    final d = ts.toDate();
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} • ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";
  }

  Widget _productCard(Map<String, dynamic> orderData, ThemeProvider theme) {
    final items = (orderData['items'] as List?) ?? [];
    final item = items.isNotEmpty ? Map<String, dynamic>.from(items.first) : {};
    final image = item['image'] ?? '';
    final name = item['name'] ?? 'Product';
    final price = (item['price'] ?? 0).toString();
    final qty = (item['quantity'] ?? 1).toString();
    final status = (orderData['status'] ?? '').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: theme.cardDecoration(radius: 16),
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: image.isNotEmpty
              ? Image.network(image, width: 70, height: 70, fit: BoxFit.cover)
              : Container(
              width: 70,
              height: 70,
              color: theme.currentTheme.secondaryText.withOpacity(0.1),
              child: Icon(Icons.image, color: theme.currentTheme.iconColor)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child:
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ShaderMask(
              shaderCallback: (bounds) => theme.accentGradient.createShader(bounds),
              child: Text(name,
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
            ),
            const SizedBox(height: 4),
            Text("Rs. $price • Qty: $qty",
                style: GoogleFonts.poppins(color: theme.currentTheme.secondaryText)),
            const SizedBox(height: 4),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: theme.currentTheme.secondaryText.withOpacity(0.1)),
              child: Text(_friendlyStatusText(status),
                  style: GoogleFonts.poppins(
                      color: theme.currentTheme.secondaryText, fontSize: 12)),
            ),
          ]),
        )
      ]),
    );
  }

  Widget _buildTimeline(
      BuildContext context, List<Map<String, dynamic>> history, String currentStatus, ThemeProvider theme) {
    final screenWidth = MediaQuery.of(context).size.width;

    final double baseGlow = (screenWidth / 25).clamp(6.0, 15.0);
    final double spread = (screenWidth / 80).clamp(2.0, 5.0);

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          clipBehavior: Clip.none,
          padding: EdgeInsets.only(top: 8, bottom: 80, left: baseGlow + spread + 10, right: 10),
          itemCount: history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (context, i) {
            final h = history[i];
            final s = h['status'] ?? '';
            final meta = _statusMeta(s, theme);
            final ts = h['timestamp'] as Timestamp?;
            final isActive =
                s.toString().toLowerCase() == currentStatus.toLowerCase();
            final gradientColors = meta['gradient'] as List<Color>;
            final scale = isActive ? 1.1 + (_pulseController.value * 0.2) : 1.0;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline column
                  Column(
                    children: [
                      if (i != 0)
                        Container(
                          width: 3,
                          height: 20,
                          decoration: BoxDecoration(
                            gradient: theme.accentGradient,
                          ),
                        ),
                      Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: gradientColors),
                            boxShadow: isActive
                                ? [
                              BoxShadow(
                                color:
                                gradientColors.first.withOpacity(0.7),
                                blurRadius: baseGlow,
                                spreadRadius: spread,
                              )
                            ]
                                : [],
                          ),
                          child: Icon(meta['icon'], color: Colors.black, size: 22),
                        ),
                      ),
                      if (i != history.length - 1)
                        Container(
                          width: 3,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: theme.accentGradient,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  // Status Card
                  Expanded(
                    child: Container(
                      height: 80,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: theme.cardDecoration(radius: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => theme.accentGradient.createShader(bounds),
                            child: Text(s,
                                style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15)),
                          ),
                          Text(_formatDate(ts),
                              textAlign: TextAlign.right,
                              style: GoogleFonts.poppins(
                                  color: theme.currentTheme.secondaryText.withOpacity(0.7), fontSize: 11)),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: _fetchOrder(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(child: CircularProgressIndicator(color: theme.currentTheme.accentColor)));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                  child: Text("Order not found",
                      style: GoogleFonts.poppins(color: theme.currentTheme.primaryText))));
        }

        final data = snapshot.data!.data()!;
        final currentStatus = (data['status'] ?? '').toString();
        final history = ((data['history'] ?? []) as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
          ..sort((a, b) {
            final at = (a['timestamp'] as Timestamp?)?.toDate();
            final bt = (b['timestamp'] as Timestamp?)?.toDate();
            return at!.compareTo(bt!);
          });

        return Container(
          decoration: theme.backgroundDecoration,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: theme.currentTheme.primaryText),
              title: ShaderMask(
                shaderCallback: (bounds) => theme.accentGradient.createShader(bounds),
                child: Text("Track Order",
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_friendlyStatusText(currentStatus),
                    style: GoogleFonts.poppins(
                        color: theme.currentTheme.secondaryText, fontSize: 15)),
                const SizedBox(height: 12),
                _productCard(data, theme),
                const SizedBox(height: 8),
                Expanded(
                    child: ClipRect(
                      child: _buildTimeline(context, history, currentStatus, theme),
                    )),
              ]),
            ),
          ),
        );
      },
    );
  }
}