//orders_page.dart
import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> with SingleTickerProviderStateMixin {
  static const int _pageSize = 10;
  final List<DocumentSnapshot> _allDocs = [];
  DocumentSnapshot? _lastDoc;
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _totalOrders = 0;
  final Set<String> _selectedOrders = {};
  bool _selectAll = false;

  String? _statusFilter;
  DateTime? _selectedDate;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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
    _loadOrders();
    _getTotalOrders();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _getTotalOrders() async {
    Query query = FirebaseFirestore.instance.collection('orders');
    if (_selectedDate != null) {
      final start = DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day);
      final end = start.add(const Duration(days: 1));
      query = query.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start));
      query = query.where('createdAt', isLessThan: Timestamp.fromDate(end));
    }
    final snapshot = await query.count().get();
    setState(() => _totalOrders = snapshot.count ?? 0);
  }

  Future<void> _loadOrders({bool nextPage = false, bool prevPage = false, bool resetPage = false}) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      Query query = FirebaseFirestore.instance.collection('orders');

      if (_selectedDate != null) {
        final start = DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day);
        final end = start.add(const Duration(days: 1));
        query = query.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start));
        query = query.where('createdAt', isLessThan: Timestamp.fromDate(end));
      }

      query = query.orderBy('createdAt', descending: true);

      if (resetPage) {
        _currentPage = 1;
        _lastDoc = null;
      } else if (nextPage && _lastDoc != null) {
        query = query.startAfterDocument(_lastDoc!);
        _currentPage++;
      } else if (prevPage && _currentPage > 1) {
        _currentPage--;
        query = FirebaseFirestore.instance.collection('orders');
        if (_selectedDate != null) {
          final start = DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day);
          final end = start.add(const Duration(days: 1));
          query = query.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start));
          query = query.where('createdAt', isLessThan: Timestamp.fromDate(end));
        }
        query = query.orderBy('createdAt', descending: true);
      }

      query = query.limit(_pageSize);
      final snapshot = await query.get();
      var docs = snapshot.docs;

      if (_statusFilter != null && _statusFilter!.isNotEmpty) {
        docs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data['status']?.toString().toLowerCase() ?? '';
          return status == _statusFilter!.toLowerCase();
        }).toList();
      }

      _allDocs.clear();
      _allDocs.addAll(docs);
      _lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      _hasMore = snapshot.docs.length == _pageSize;

      await _getTotalOrders();
    } catch (e) {
      print('Error loading orders: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading orders: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
        'status': newStatus,
        'history': FieldValue.arrayUnion([
          {'status': newStatus, 'timestamp': Timestamp.now()}
        ]),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to $newStatus'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      _loadOrders();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showOrderDetails(BuildContext context, Map<String, dynamic> data, String orderId) {
    final items = List<Map<String, dynamic>>.from(data['items'] ?? []);
    final history = List<Map<String, dynamic>>.from(data['history'] ?? []);

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.7,
          constraints: const BoxConstraints(maxWidth: 800),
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
            border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Column(
                children: [
                  // Compact Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.amber.withOpacity(0.2), Colors.transparent],
                      ),
                      border: Border(
                        bottom: BorderSide(color: Colors.amber.withOpacity(0.3)),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.receipt_long, color: Colors.amber, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Order Details",
                                  style: GoogleFonts.orbitron(
                                    color: Colors.amber,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "ID: ${orderId.substring(0, 8).toUpperCase()}",
                                  style: GoogleFonts.robotoMono(
                                    color: Colors.white54,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _buildActionButton(
                              icon: Icons.download_rounded,
                              label: 'Download',
                              onPressed: () => _downloadPdf(data, orderId),
                            ),
                            const SizedBox(width: 6),
                            _buildActionButton(
                              icon: Icons.print_rounded,
                              label: 'Print',
                              onPressed: () => _printPdf(data, orderId),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close, color: Colors.white, size: 20),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoCard([
                            _buildInfoRow(Icons.person, 'Customer', data['userName'] ?? 'N/A'),
                            _buildInfoRow(Icons.phone, 'Phone', data['phone'] ?? '-'),
                            _buildInfoRow(Icons.location_on, 'Address', data['address'] ?? '-'),
                            _buildInfoRow(Icons.payment, 'Payment', data['paymentMethod'] ?? 'N/A'),
                            _buildInfoRow(
                              Icons.attach_money,
                              'Total Amount',
                              'Rs ${data['totalAmount'] ?? 0}',
                              valueColor: Colors.greenAccent,
                            ),
                          ]),
                          const SizedBox(height: 16),
                          _buildSectionHeader('Order Items', Icons.shopping_bag),
                          const SizedBox(height: 8),
                          ...items.map((item) => _buildItemCard(item)),
                          const SizedBox(height: 16),
                          _buildSectionHeader('Order History', Icons.history),
                          const SizedBox(height: 8),
                          _buildHistoryTimeline(history),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.amber.withOpacity(0.2),
        foregroundColor: Colors.amber,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: Colors.amber.withOpacity(0.3)),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.2)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: valueColor ?? Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.amber, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.orbitron(
            color: Colors.amber,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(Map<String, dynamic> item) {
    final colorCode = (item['colorCode'] ?? '').toString();
    final selectedColor = item['selectedColor'] ?? '';
    Color parsedColor = Colors.grey;
    if (colorCode.startsWith('#')) {
      try {
        parsedColor = Color(int.parse(colorCode.substring(1), radix: 16) + 0xFF000000);
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.network(
              item['image'] ?? '',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[800],
                child: const Icon(Icons.image_not_supported, color: Colors.white54, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? '',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _buildBadge('Qty: ${item['quantity']}', Colors.blue),
                    const SizedBox(width: 6),
                    _buildBadge('Rs ${item['price']}', Colors.green),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'Color: $selectedColor',
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: parsedColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: GoogleFonts.robotoMono(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildHistoryTimeline(List<Map<String, dynamic>> history) {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            'No history available',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withOpacity(0.2)),
      ),
      child: Column(
        children: history.asMap().entries.map((entry) {
          final h = entry.value;
          final ts = (h['timestamp'] as Timestamp?)?.toDate();
          final isLast = entry.key == history.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.5),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 30,
                      color: Colors.amber.withOpacity(0.3),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        h['status'] ?? '',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (ts != null)
                        Text(
                          ts.toString().substring(0, 16),
                          style: GoogleFonts.robotoMono(
                            color: Colors.white54,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Future<void> _downloadPdf(Map<String, dynamic> data, String orderId) async {
    final pdf = await _generatePdf(data, orderId);
    final bytes = await pdf.save();
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', 'order_${orderId.substring(0, 8)}.pdf')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  Future<void> _printPdf(Map<String, dynamic> data, String orderId) async {
    final pdf = await _generatePdf(data, orderId);
    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  Future<pw.Document> _generatePdf(Map<String, dynamic> data, String orderId) async {
    final pdf = pw.Document();
    final items = List<Map<String, dynamic>>.from(data['items'] ?? []);

    // Load logo from assets
    pw.ImageProvider? logoImage;
    try {
      final ByteData imageData = await rootBundle.load('assets/logo.png');
      logoImage = pw.MemoryImage(imageData.buffer.asUint8List());
    } catch (e) {
      print('Error loading logo: $e');
    }

    // Get order date
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final dateStr = createdAt != null
        ? '${createdAt.day}/${createdAt.month}/${createdAt.year}'
        : 'N/A';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with Logo and Shop Name
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (logoImage != null)
                        pw.Image(logoImage, width: 80, height: 80),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        'BuyFly Shop',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'Abbottabad, Pakistan',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.Text(
                        'Phone: 03459625775',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'ORDER INVOICE',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'Order ID: ${orderId.substring(0, 12).toUpperCase()}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        'Date: $dateStr',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 30),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 20),

              // Customer Information Section
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'CUSTOMER INFORMATION',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Name: ${data['userName'] ?? 'N/A'}',
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'Phone: ${data['phone'] ?? '-'}',
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Payment: ${data['paymentMethod'] ?? 'N/A'}',
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Container(
                              width: 200,
                              child: pw.Text(
                                'Address: ${data['address'] ?? '-'}',
                                style: const pw.TextStyle(fontSize: 11),
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 25),

              // Order Items Table
              pw.Text(
                'ORDER ITEMS',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),

              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey300,
                    ),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Item',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Color',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Qty',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Price',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                          textAlign: pw.TextAlign.right,
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Total',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                          textAlign: pw.TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  // Table Rows
                  ...items.map((item) {
                    final itemTotal = (item['quantity'] ?? 0) * (item['price'] ?? 0);
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            item['name'] ?? '',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            item['selectedColor'] ?? '',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            '${item['quantity']}',
                            style: const pw.TextStyle(fontSize: 10),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Rs ${item['price']}',
                            style: const pw.TextStyle(fontSize: 10),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Rs $itemTotal',
                            style: const pw.TextStyle(fontSize: 10),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),

              pw.SizedBox(height: 20),

              // Total Section with Shipping
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 250,
                    padding: const pw.EdgeInsets.all(15),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey200,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      children: [
                        // Subtotal
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'Subtotal:',
                              style: const pw.TextStyle(
                                fontSize: 12,
                              ),
                            ),
                            pw.Text(
                              'Rs ${(data['totalAmount'] ?? 200) - 200}',
                              style: const pw.TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 8),
                        // Shipping Cost
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'Shipping Cost:',
                              style: const pw.TextStyle(
                                fontSize: 12,
                              ),
                            ),
                            pw.Text(
                              'Rs 200',
                              style: const pw.TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 8),
                        pw.Divider(thickness: 1),
                        pw.SizedBox(height: 8),
                        // Total Amount
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'TOTAL AMOUNT:',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              'Rs ${data['totalAmount'] ?? 0}',
                              style: pw.TextStyle(
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              // Footer
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'Thank you for Shopping!',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'For any queries, please contact us at the above number',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending_actions;
      case 'shipped':
        return Icons.local_shipping;
      case 'out for delivery':
        return Icons.delivery_dining;
      case 'delivered':
        return Icons.check_circle;
      default:
        return Icons.info;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'shipped':
        return Colors.blue;
      case 'out for delivery':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    const availableStatuses = ['Pending', 'Shipped', 'Out for Delivery', 'Delivered'];
    final totalPages = (_totalOrders / _pageSize).ceil();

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
            // Compact Header with Pagination
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                      gradient: LinearGradient(colors: [Colors.amber, Colors.amber.shade700]),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.shopping_cart, color: Colors.black, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Orders Management',
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Total: $_totalOrders',
                        style: GoogleFonts.robotoMono(
                          color: Colors.amber,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Pagination in header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: _currentPage > 1 && !_isLoading
                              ? () => _loadOrders(prevPage: true)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                          color: _currentPage > 1 ? Colors.amber : Colors.grey,
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.amber.withOpacity(0.2), Colors.amber.withOpacity(0.1)],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Page $_currentPage${totalPages > 0 ? '/$totalPages' : ''}',
                            style: GoogleFonts.robotoMono(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _hasMore && !_isLoading
                              ? () => _loadOrders(nextPage: true)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                          color: _hasMore ? Colors.amber : Colors.grey,
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Showing ${_allDocs.length}',
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _loadOrders(resetPage: true),
                    icon: const Icon(Icons.refresh, color: Colors.amber, size: 18),
                    tooltip: 'Refresh',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                  ),
                ],
              ),
            ),

            // Compact Filters
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.amber.withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
                border: Border(
                  bottom: BorderSide(color: Colors.amber.withOpacity(0.2)),
                ),
              ),
              child: Row(
                children: [
                  // Status Filter
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: DropdownButton<String>(
                      dropdownColor: const Color(0xFF1a1a2e),
                      value: _statusFilter,
                      hint: Text(
                        'All Status',
                        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
                      ),
                      icon: const Icon(Icons.keyboard_arrow_down, color: Colors.amber, size: 16),
                      underline: const SizedBox(),
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 11),
                      items: ['Pending', 'Shipped', 'Out for Delivery', 'Delivered']
                          .map((s) => DropdownMenuItem(
                        value: s,
                        child: Row(
                          children: [
                            Icon(_getStatusIcon(s), color: _getStatusColor(s), size: 12),
                            const SizedBox(width: 6),
                            Text(s),
                          ],
                        ),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => _statusFilter = value);
                        _loadOrders(resetPage: true);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Date Filter
                  ElevatedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: Colors.amber,
                                surface: Color(0xFF1a1a2e),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                        _loadOrders(resetPage: true);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 12),
                    label: Text(
                      _selectedDate != null
                          ? _selectedDate!.toLocal().toString().split(' ')[0]
                          : 'Select Date',
                      style: GoogleFonts.poppins(fontSize: 11),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.05),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.amber.withOpacity(0.3)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Clear Filters
                  if (_statusFilter != null || _selectedDate != null)
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _statusFilter = null;
                          _selectedDate = null;
                        });
                        _loadOrders(resetPage: true);
                      },
                      icon: const Icon(Icons.clear_all, size: 12),
                      label: Text('Clear', style: GoogleFonts.poppins(fontSize: 11)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.2),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.red.withOpacity(0.3)),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Table
            Expanded(
              child: _isLoading
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        color: Colors.amber,
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading orders...',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
                  : _allDocs.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inbox,
                      size: 60,
                      color: Colors.white.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No orders found',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    if (_statusFilter != null || _selectedDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _statusFilter = null;
                              _selectedDate = null;
                            });
                            _loadOrders(resetPage: true);
                          },
                          child: Text(
                            'Clear filters',
                            style: GoogleFonts.poppins(color: Colors.amber),
                          ),
                        ),
                      ),
                  ],
                ),
              )
                  : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.02),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.amber.withOpacity(0.2),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(
                          Colors.amber.withOpacity(0.1),
                        ),
                        headingRowHeight: 40,
                        dataRowHeight: 50,
                        headingTextStyle: GoogleFonts.orbitron(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                        dataTextStyle: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                        columnSpacing: 20,
                        horizontalMargin: 12,
                        columns: [
                          DataColumn(
                            label: SizedBox(
                              width: 30,
                              child: Checkbox(
                                value: _selectAll,
                                onChanged: (value) {
                                  setState(() {
                                    _selectAll = value ?? false;
                                    if (_selectAll) {
                                      _selectedOrders.addAll(_allDocs.map((doc) => doc.id));
                                    } else {
                                      _selectedOrders.clear();
                                    }
                                  });
                                },
                                activeColor: Colors.amber,
                                checkColor: Colors.black,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: 150,
                              child: Row(
                                children: [
                                  Icon(Icons.person, color: Colors.amber, size: 12),
                                  SizedBox(width: 4),
                                  Text('CUSTOMER'),
                                ],
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: 120,
                              child: Row(
                                children: [
                                  Icon(Icons.phone, color: Colors.amber, size: 12),
                                  SizedBox(width: 4),
                                  Text('PHONE'),
                                ],
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: 100,
                              child: Row(
                                children: [
                                  Icon(Icons.attach_money, color: Colors.amber, size: 12),
                                  SizedBox(width: 4),
                                  Text('AMT'),
                                ],
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: 115,
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today, color: Colors.amber, size: 12),
                                  SizedBox(width: 4),
                                  Text('DATE'),
                                ],
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: 130,
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.amber, size: 12),
                                  SizedBox(width: 4),
                                  Text('STATUS'),
                                ],
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: 150,
                              child: Row(
                                children: [
                                  Icon(Icons.settings, color: Colors.amber, size: 12),
                                  SizedBox(width: 4),
                                  Text('ACTIONS'),
                                ],
                              ),
                            ),
                          ),
                        ],
                        rows: _allDocs.asMap().entries.map((entry) {
                          final index = entry.key;
                          final order = entry.value;
                          final data = order.data() as Map<String, dynamic>;
                          final user = data['userName'] ?? 'Unknown';
                          final phone = data['phone'] ?? '-';
                          final total = data['totalAmount'] ?? 0;
                          final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
                          final rawStatus = data['status']?.toString() ?? 'Pending';
                          final normalizedStatus = availableStatuses.firstWhere(
                                (status) => status.toLowerCase() == rawStatus.toLowerCase(),
                            orElse: () => availableStatuses.first,
                          );

                          final isSelected = _selectedOrders.contains(order.id);

                          return DataRow(
                            color: MaterialStateProperty.resolveWith<Color?>((states) {
                              if (states.contains(MaterialState.hovered)) {
                                return Colors.amber.withOpacity(0.05);
                              }
                              if (index % 2 == 0) {
                                return Colors.white.withOpacity(0.02);
                              }
                              return null;
                            }),
                            cells: [
                              DataCell(
                                Checkbox(
                                  value: isSelected,
                                  onChanged: (value) {
                                    setState(() {
                                      if (value == true) {
                                        _selectedOrders.add(order.id);
                                        _showOrderDetails(context, data, order.id);
                                      } else {
                                        _selectedOrders.remove(order.id);
                                      }
                                      _selectAll = _selectedOrders.length == _allDocs.length;
                                    });
                                  },
                                  activeColor: Colors.amber,
                                  checkColor: Colors.black,
                                ),
                              ),

                              DataCell(
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.amber, Colors.amber.shade700],
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          user[0].toUpperCase(),
                                          style: GoogleFonts.poppins(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(user),
                                  ],
                                ),
                                onTap: () => _showOrderDetails(context, data, order.id),
                              ),
                              DataCell(
                                Text(phone),
                                onTap: () => _showOrderDetails(context, data, order.id),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: Colors.green.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Text(
                                    'Rs ${total.toStringAsFixed(0)}',
                                    style: GoogleFonts.robotoMono(
                                      color: Colors.greenAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                onTap: () => _showOrderDetails(context, data, order.id),
                              ),
                              DataCell(
                                Text(
                                  createdAt != null
                                      ? createdAt.toString().substring(0, 10)
                                      : '-',
                                  style: GoogleFonts.robotoMono(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                                onTap: () => _showOrderDetails(context, data, order.id),
                              ),
                              DataCell(
                                InkWell(
                                  onTap: () => _showOrderDetails(context, data, order.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(normalizedStatus).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: _getStatusColor(normalizedStatus).withOpacity(0.5),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _getStatusIcon(normalizedStatus),
                                          color: _getStatusColor(normalizedStatus),
                                          size: 12,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          normalizedStatus,
                                          style: GoogleFonts.poppins(
                                            color: _getStatusColor(normalizedStatus),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: Colors.amber.withOpacity(0.3),
                                    ),
                                  ),
                                  child: DropdownButton<String>(
                                    dropdownColor: const Color(0xFF1a1a2e),
                                    value: normalizedStatus,
                                    underline: const SizedBox(),
                                    icon: const Icon(
                                      Icons.arrow_drop_down,
                                      color: Colors.amber,
                                      size: 18,
                                    ),
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                    onChanged: (value) {
                                      if (value != null && value != normalizedStatus) {
                                        _updateOrderStatus(order.id, value);
                                      }
                                    },
                                    items: availableStatuses
                                        .map((status) => DropdownMenuItem(
                                      value: status,
                                      child: Row(
                                        children: [
                                          Icon(
                                            _getStatusIcon(status),
                                            color: _getStatusColor(status),
                                            size: 12,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(status),
                                        ],
                                      ),
                                    ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}