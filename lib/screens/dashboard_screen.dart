// dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/sidebar.dart';
import '../widgets/topbar.dart';
import 'pages/orders_page.dart';
import 'pages/products_page.dart';
import 'pages/categories_page.dart';
import 'pages/users_page.dart';
import 'pages/reviews_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  String _selectedPage = 'Dashboard';
  String _previousPage = 'Dashboard';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Dashboard stats
  int _totalOrders = 0;
  int _totalProducts = 0;
  int _totalUsers = 0;
  int _totalReviews = 0;
  double _totalRevenue = 0;
  bool _isLoadingStats = true;

  // Track if we need to refresh stats
  bool _needsRefresh = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();
    // Load stats immediately on init
    _loadDashboardStats();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardStats() async {
    if (!mounted) return;

    setState(() => _isLoadingStats = true);
    try {
      // Get orders count and revenue
      final ordersSnapshot = await FirebaseFirestore.instance.collection('orders').get();
      _totalOrders = ordersSnapshot.docs.length;

      // Calculate total revenue from all orders
      _totalRevenue = 0;
      for (var doc in ordersSnapshot.docs) {
        final data = doc.data();
        final totalAmount = data['totalAmount'];
        if (totalAmount != null) {
          _totalRevenue += (totalAmount is int) ? totalAmount.toDouble() : (totalAmount as double);
        }
      }

      // Get products count
      final productsSnapshot = await FirebaseFirestore.instance.collection('products').count().get();
      _totalProducts = productsSnapshot.count ?? 0;

      // Get actual users count by fetching all user documents
      final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();
      _totalUsers = usersSnapshot.docs.length;

      // Get reviews count
      final reviewsSnapshot = await FirebaseFirestore.instance.collection('reviews').count().get();
      _totalReviews = reviewsSnapshot.count ?? 0;

      print('Dashboard Stats Loaded:');
      print('Total Orders: $_totalOrders');
      print('Total Revenue: Rs $_totalRevenue');
      print('Total Products: $_totalProducts');
      print('Total Users: $_totalUsers (actual count)');
      print('Total Reviews: $_totalReviews');

      _needsRefresh = false;

    } catch (e) {
      print('Error loading stats: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading dashboard stats: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingStats = false);
      }
    }
  }

  void _onPageChanged(String newPage) {
    setState(() {
      _previousPage = _selectedPage;
      _selectedPage = newPage;

      // Mark that we need to refresh when returning to dashboard
      if (newPage != 'Dashboard') {
        _needsRefresh = true;
      }
    });
  }

  Widget _getPage() {
    // Refresh stats when returning to dashboard if needed
    if (_selectedPage == 'Dashboard' && _needsRefresh) {
      // Use addPostFrameCallback to avoid calling setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _needsRefresh) {
          _loadDashboardStats();
        }
      });
    }

    switch (_selectedPage) {
      case 'Orders':
        return const OrdersPage();
      case 'Products':
        return const ProductsPage();
      case 'Categories':
        return const CategoriesPage();
      case 'Users':
        return const UsersPage();
      case 'Reviews':
        return const ReviewsPage();
      default:
        return _buildDashboardHome();
    }
  }

  Widget _buildDashboardHome() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header - COMPACT VERSION
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.amber.withOpacity(0.2),
                      Colors.purple.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.1),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber, Colors.amber.shade700],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.4),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.dashboard, color: Colors.black, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to BuyFly Admin Panel',
                            style: GoogleFonts.orbitron(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage your e-commerce platform with ease',
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.green.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, color: Colors.green, size: 10),
                          const SizedBox(width: 6),
                          Text(
                            'System Online',
                            style: GoogleFonts.poppins(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Stats Cards - COMPACT VERSION
              if (_isLoadingStats)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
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
                          'Loading dashboard statistics...',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 4;
                    double aspectRatio = 2.2;
                    if (constraints.maxWidth < 600) {
                      crossAxisCount = 2;
                      aspectRatio = 1.5;
                    } else if (constraints.maxWidth < 1000) {
                      crossAxisCount = 3;
                      aspectRatio = 1.8;
                    }

                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: aspectRatio,
                      children: [
                        _buildStatCard(
                          title: 'Total Orders',
                          value: _totalOrders.toString(),
                          icon: Icons.shopping_cart,
                          gradient: [Colors.blue, Colors.blue.shade700],
                          iconColor: Colors.blue,
                          onTap: () => _onPageChanged('Orders'),
                        ),
                        _buildStatCard(
                          title: 'Total Products',
                          value: _totalProducts.toString(),
                          icon: Icons.inventory,
                          gradient: [Colors.purple, Colors.purple.shade700],
                          iconColor: Colors.purple,
                          onTap: () => _onPageChanged('Products'),
                        ),
                        _buildStatCard(
                          title: 'Total Users',
                          value: _totalUsers.toString(),
                          icon: Icons.people,
                          gradient: [Colors.green, Colors.green.shade700],
                          iconColor: Colors.green,
                          onTap: () => _onPageChanged('Users'),
                        ),
                        _buildStatCard(
                          title: 'Total Revenue',
                          value: 'Rs ${_totalRevenue.toStringAsFixed(0)}',
                          icon: Icons.monetization_on,
                          gradient: [Colors.amber, Colors.amber.shade700],
                          iconColor: Colors.amber,
                        ),
                      ],
                    );
                  },
                ),

              const SizedBox(height: 32),

              // Quick Actions
              Text(
                'Quick Actions',
                style: GoogleFonts.orbitron(
                  color: Colors.amber,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = 3;
                  double aspectRatio = 3.5;
                  if (constraints.maxWidth < 600) {
                    crossAxisCount = 1;
                    aspectRatio = 4;
                  } else if (constraints.maxWidth < 1000) {
                    crossAxisCount = 2;
                    aspectRatio = 3.5;
                  }

                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: aspectRatio,
                    children: [
                      _buildQuickActionCard(
                        title: 'View Orders',
                        subtitle: 'Manage customer orders',
                        icon: Icons.receipt_long,
                        color: Colors.blue,
                        onTap: () => _onPageChanged('Orders'),
                      ),
                      _buildQuickActionCard(
                        title: 'Manage Products',
                        subtitle: 'Add or edit products',
                        icon: Icons.inventory_2,
                        color: Colors.purple,
                        onTap: () => _onPageChanged('Products'),
                      ),
                      _buildQuickActionCard(
                        title: 'View Reviews',
                        subtitle: 'Check customer feedback',
                        icon: Icons.star_rate,
                        color: Colors.orange,
                        onTap: () => _onPageChanged('Reviews'),
                      ),
                      _buildQuickActionCard(
                        title: 'User Management',
                        subtitle: 'Manage user accounts',
                        icon: Icons.person_outline,
                        color: Colors.green,
                        onTap: () => _onPageChanged('Users'),
                      ),
                      _buildQuickActionCard(
                        title: 'Categories',
                        subtitle: 'Organize products',
                        icon: Icons.category,
                        color: Colors.teal,
                        onTap: () => _onPageChanged('Categories'),
                      ),
                      _buildQuickActionCard(
                        title: 'Refresh Stats',
                        subtitle: 'Update dashboard data',
                        icon: Icons.refresh,
                        color: Colors.amber,
                        onTap: () {
                          _loadDashboardStats();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Refreshing dashboard statistics...',
                                style: GoogleFonts.poppins(),
                              ),
                              backgroundColor: Colors.amber,
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required List<Color> gradient,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.05),
                Colors.white.withOpacity(0.02),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: iconColor.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: iconColor.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: gradient),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: Colors.white, size: 16),
                    ),
                    if (onTap != null)
                      Icon(
                        Icons.arrow_forward_ios,
                        color: iconColor.withOpacity(0.5),
                        size: 10,
                      ),
                  ],
                ),
                const Expanded(child: SizedBox()),
                Text(
                  value,
                  style: GoogleFonts.orbitron(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: 1.0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    height: 1.0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: color.withOpacity(0.5),
                size: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SideBar(
            onItemSelected: _onPageChanged,
            selectedItem: _selectedPage,
          ),
          Expanded(
            child: Column(
              children: [
                const TopBar(),
                Expanded(
                  child: Container(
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
                    child: _getPage(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}