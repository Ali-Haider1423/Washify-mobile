import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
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
                itemCount: filteredOrders.length + (showStats ? 2 : 0), // +2 for Stats and Price Card
                itemBuilder: (context, index) {
                  if (showStats) {
                    if (index == 0) return _buildStatsSection(allOrders);
                    if (index == 1) return _buildPriceCard(context, user.uid);
                    return _buildOrderCard(context, filteredOrders[index - 2]);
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

  Widget _buildPriceCard(BuildContext context, String uid) {
    return StreamBuilder<UserModel?>(
      stream: context.read<DatabaseService>().getUserStream(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
           return SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }
        double currentPrice = snapshot.data?.pricePerWash ?? 10.0;
        return Container(
          margin: EdgeInsets.only(bottom: 24),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: Offset(0, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text('Your Rate', style: TextStyle(color: Colors.grey, fontSize: 14)),
                   SizedBox(height: 4),
                   Text('Rs. ${currentPrice.toStringAsFixed(0)} / wash', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
                ],
              ),
              TextButton.icon(
                onPressed: () => _showEditPriceDialog(context, uid, currentPrice),
                icon: Icon(Icons.edit, size: 16),
                label: Text('Edit'),
                style: TextButton.styleFrom(foregroundColor: WashifyColors.primary),
              )
            ],
          ),
        );
      },
    );
  }

  void _showEditPriceDialog(BuildContext context, String uid, double currentPrice) {
    TextEditingController controller = TextEditingController(text: currentPrice.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Set Price',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
              ),
              SizedBox(height: 8),
              Text(
                'Enter your service rate per wash below.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50], // Light grey bg for input
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    prefixText: 'Rs. ',
                    prefixStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey[400]),
                    suffixText: 'PKR',
                    suffixStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                         padding: EdgeInsets.symmetric(vertical: 16),
                         foregroundColor: Colors.grey[600],
                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text('Cancel', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: WashifyColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: WashifyColors.primary.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 5))],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          double? newPrice = double.tryParse(controller.text);
                          if (newPrice != null) {
                            await context.read<DatabaseService>().updateUserPrice(uid, newPrice);
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text('Save Price', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: Offset(0, 4))],
        ),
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

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    return Container(
      margin: EdgeInsets.only(bottom: 24),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
      ),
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
                    Text('${order.items.length} Items • ${order.date.substring(0, 10)}', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(order.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(color: _getStatusColor(order.status), fontWeight: FontWeight.bold, fontSize: 12),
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