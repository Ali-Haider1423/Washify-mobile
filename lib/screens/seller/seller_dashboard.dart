import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import '../../models/order_model.dart';
import '../chat/chat_list_screen.dart';
import '../../widgets/gradient_header.dart';
import '../../widgets/fade_in_slide.dart';
import '../../widgets/scale_button.dart';
import '../../widgets/modern_card.dart';
import '../../widgets/modern_button.dart';
import '../../theme.dart';
import '../auth/login_screen.dart';

import 'seller_profile.dart';
import '../../widgets/order_details_dialog.dart';

import 'dart:ui'; // Added for Glassmorphism

class SellerDashboardScreen extends StatefulWidget {
  @override
  _SellerDashboardScreenState createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  int _currentIndex = 0;
  
  // Pages for each tab
  final List<Widget> _pages = [
    SellerOrdersTab(statusFilter: 'Pending'),
    SellerOrdersTab(statusFilter: 'In Progress'),
    SellerOrdersTab(statusFilter: 'Completed'), // Restored Completed Tab
    ChatListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Content scrolls behind
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 25, offset: Offset(0, -5))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              color: Colors.white.withOpacity(0.7),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) => setState(() => _currentIndex = index),
                selectedItemColor: WashifyColors.primary,
                unselectedItemColor: Colors.grey,
                showUnselectedLabels: true,
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
                items: [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_outlined, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                    activeIcon: Icon(Icons.dashboard, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                    label: 'New'
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.local_laundry_service_outlined, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                    activeIcon: Icon(Icons.local_laundry_service, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                    label: 'Active'
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.check_circle_outline, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                    activeIcon: Icon(Icons.check_circle, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                    label: 'Completed'
                  ),
                  BottomNavigationBarItem(
                    icon: StreamBuilder<int>(
                      stream: context.read<DatabaseService>().getUnreadChatsCountStream(context.read<User?>()?.uid ?? ''),
                      builder: (context, snapshot) {
                        int count = snapshot.data ?? 0;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(Icons.chat_bubble_outline, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                            if (count > 0)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                  child: Text('', style: TextStyle(fontSize: 0)), 
                                ),
                              )
                          ],
                        );
                      }
                    ),
                    activeIcon: Icon(Icons.chat_bubble, shadows: [Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))]),
                    label: 'Chat'
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SellerOrdersTab extends StatelessWidget {
  final String statusFilter;
  
  const SellerOrdersTab({required this.statusFilter});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    if (user == null) return Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: WashifyColors.background,
      body: Stack(
        children: [
          // Mixed Header Layer
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: StreamBuilder<UserModel?>(
              stream: context.read<DatabaseService>().getUserStream(user.uid),
              builder: (context, snapshot) {
                final userModel = snapshot.data;
                return GradientHeader(
                  title: statusFilter == 'Pending' ? 'Dashboard' : statusFilter,
                  subtitle: statusFilter == 'Pending' ? 'Welcome, ${userModel?.name ?? user.displayName ?? "Partner"}' : 'Manage Orders',
                  location: userModel?.area ?? 'Set Location',
                  height: 190,
                  bottomPadding: 50,
                );
              }
            ),
          ),
          
          // Content Layer
          StreamBuilder<List<OrderModel>>(
            stream: context.read<DatabaseService>().getOrdersStream(user.uid, 'seller'),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              
              final allOrders = snapshot.data ?? [];
              final filteredOrders = allOrders.where((o) => o.status == statusFilter).toList();
              final showStats = statusFilter == 'Pending';

              if (filteredOrders.isEmpty && !showStats) {
                 return Positioned.fill(
                   top: 150,
                   child: Center(child: Text('No $statusFilter orders', style: TextStyle(color: Colors.grey))),
                 );
              }

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(24, 125, 24, 24), // Approx 35% overlap
                itemCount: filteredOrders.length + (showStats ? 1 : 0), // +1 for Stats only
                itemBuilder: (context, index) {
                  if (showStats) {
                    if (index == 0) return _buildStatsSection(allOrders);
                    return _buildOrderCard(context, filteredOrders[index - 1]);
                  }
                  return _buildOrderCard(context, filteredOrders[index]);
                },
              );
            },
          ),

          // Profile Button (Top Right)
          Positioned(
            top: 50, // SafeArea top padding usually around 40-50
            right: 24,
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => SellerProfileScreen()));
              },
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Icon(Icons.person, color: WashifyColors.primary, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(List<OrderModel> orders) {
    int activeJobs = orders.where((o) => o.status == 'In Progress').length;
    double earnings = orders.where((o) => o.status == 'Completed').fold(0, (sum, o) => sum + o.amount);

    return Container(
      margin: EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          _buildStatCard('Active Jobs', '$activeJobs', Icons.local_laundry_service, Colors.orange),
          SizedBox(width: 16),
          _buildStatCard('Total Earnings', 'Rs. ${earnings.toStringAsFixed(0)}', Icons.attach_money, Colors.green),
        ],
      ),
    );
  }



  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: FadeInSlide(
        duration: Duration(milliseconds: 600),
      child: ModernCard(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        borderRadius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
            SizedBox(height: 2),
            Text(title, style: TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'In Progress':
        return Colors.blue;
      case 'Completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getItemSummary(List<OrderItem> items) {
    if (items.isEmpty) return 'No Items';
    List<String> parts = [];
    for (var item in items) {
      parts.add('${item.quantity}x ${item.name}');
    }
    return parts.join(', ');
  }



// ...

// Inside _buildOrderCard
  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    return FadeInSlide(
      delay: 0.1,
      child: ModernCard(
        onTap: () => showDialog(
          context: context,
          builder: (_) => OrderDetailsDialog(order: order, isSeller: true),
        ),
        margin: EdgeInsets.only(bottom: 24),
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order #${order.id.split('-').last}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 4),
                      Text('${_getItemSummary(order.items)} • ${order.date.substring(0, 10)}', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (order.status == 'Completed' && !order.isStudentConfirmed) 
                          ? Colors.purple.withOpacity(0.1) 
                          : _getStatusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      (order.status == 'Completed' && !order.isStudentConfirmed)
                          ? 'Waiting Confirmation'
                          : order.status,
                      style: TextStyle(
                        color: (order.status == 'Completed' && !order.isStudentConfirmed)
                          ? Colors.purple
                          : _getStatusColor(order.status), 
                        fontWeight: FontWeight.bold, 
                        fontSize: 12
                      ),
                    ),
                  ),
              ],
            ),
            Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(height: 1)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 Expanded(
                   child: Row(
                     children: [
                       CircleAvatar(radius: 12, backgroundColor: Colors.grey[200], child: Icon(Icons.person, size: 14, color: Colors.grey)),
                       SizedBox(width: 8),
                       Expanded(
                         child: Text(
                           order.studentName, 
                           style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                           overflow: TextOverflow.ellipsis,
                         ),
                       ),
                     ],
                   ),
                 ),
                 SizedBox(width: 8),
                 Text('Rs. ${order.amount.toStringAsFixed(0)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
              ],
            ),
            if (order.status != 'Completed') ...[
              SizedBox(height: 16),
              FractionallySizedBox(
                widthFactor: 0.8,
                child: ModernButton(
                  text: order.status == 'Pending' ? 'Accept Order' : 'Mark Completed',
                  color: order.status == 'Pending' ? Colors.orange : Color(0xFF00C853),
                  padding: EdgeInsets.symmetric(vertical: 12),
                  onPressed: () {
                     String newStatus = order.status == 'Pending' ? 'In Progress' : 'Completed';
                     context.read<DatabaseService>().updateOrderStatus(order.id, newStatus);
                  },
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}