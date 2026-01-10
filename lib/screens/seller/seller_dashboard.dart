import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/order_model.dart';
import '../chat/chat_list_screen.dart';
import '../../widgets/gradient_header.dart';
import '../../theme.dart';
import '../auth/login_screen.dart';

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
    SellerOrdersTab(statusFilter: 'Completed'),
    ChatListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, -5))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            backgroundColor: Colors.white,
            selectedItemColor: Color(0xFF00B4DB),
            unselectedItemColor: Colors.grey[400],
            showUnselectedLabels: true,
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Pending'),
              BottomNavigationBarItem(icon: Icon(Icons.access_time_rounded), label: 'In Progress'),
              BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline_rounded), label: 'Completed'),
              BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Chats'),
            ],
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
            child: GradientHeader(
              title: statusFilter == 'Pending' ? 'Dashboard' : statusFilter,
              subtitle: statusFilter == 'Pending' ? 'Welcome, ${user.displayName ?? "Partner"}' : 'Manage Orders',
              height: 190,
              bottomPadding: 50, // Reduced to fix overflow
              // Trailing removed from here to avoid being blocked by ListView
            ),
          ),
          
          // Content Layer
          StreamBuilder<List<OrderModel>>(
            stream: context.read<DatabaseService>().getOrdersStream(user.uid, 'seller'),
            builder: (context, snapshot) {
              // ... stream builder existing code ...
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
                itemCount: filteredOrders.length + (showStats ? 1 : 0),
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

          // Action Layer (Logout Button) - On top of ListView
          if (statusFilter == 'Pending')
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                 child: Padding(
                   padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0), // Matches Header padding
                   child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.logout, color: Colors.white),
                      onPressed: () async {
                        await context.read<AuthService>().signOut();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => LoginScreen()),
                          (Route<dynamic> route) => false,
                        );
                      },
                    ),
                  ),
                 ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(List<OrderModel> orders) {
    int activeJobs = orders.where((o) => o.status == 'In Progress').length;
    double earnings = orders
        .where((o) => o.status == 'Completed')
        .fold(0, (sum, o) => sum + o.amount);

    return Padding(
       padding: const EdgeInsets.only(bottom: 16.0),
       child: Row(
         children: [
           _buildStatCard('Active Jobs', '$activeJobs', Icons.local_laundry_service, Color(0xFF00B4DB)),
           SizedBox(width: 16),
           _buildStatCard('Total Earnings', '\$${earnings.toStringAsFixed(2)}', Icons.attach_money, Color(0xFF2979FF)),
         ],
       ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16), // Thinner padding
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16), // Slightly smaller radius
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: Offset(0, 5))],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8), // Smaller icon background
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20), // Smaller icon
            ),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)), // Smaller font
            SizedBox(height: 2),
            Text(title, style: TextStyle(color: Colors.grey, fontSize: 11)), // Smaller title
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, 4))],
      ),
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.studentName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('\$${order.amount.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00B4DB))),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.checkroom, size: 16, color: Colors.grey),
              SizedBox(width: 8),
              Text('${order.items[0].quantity} Suits', style: TextStyle(color: Colors.grey[700])),
            ],
          ),
          if (order.status != 'Completed') ...[
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  String newStatus = order.status == 'Pending' ? 'In Progress' : 'Completed';
                  context.read<DatabaseService>().updateOrderStatus(order.id, newStatus);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: order.status == 'Pending' ? Colors.orange : Color(0xFF00C853),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                ),
                child: Text(order.status == 'Pending' ? 'Accept Order' : 'Mark as Completed'),
              ),
            )
          ]
        ],
      ),
    );
  }
}