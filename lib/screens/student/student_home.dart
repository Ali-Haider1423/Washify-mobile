import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import '../../models/order_model.dart';
import '../chat/chat_list_screen.dart';
import 'order_history_screen.dart';
import '../../widgets/gradient_header.dart';
import '../../theme.dart';
import '../auth/login_screen.dart';
import 'student_profile.dart';

class StudentHomeScreen extends StatefulWidget {
  @override
  _StudentHomeScreenState createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _pages = [
    SellerListTab(),
    OrderHistoryScreen(),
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
              BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.inventory_2_rounded), label: 'Orders'),
              BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Chats'),
            ],
          ),
        ),
      ),
    );
  }
}

class SellerListTab extends StatefulWidget {
  @override
  _SellerListTabState createState() => _SellerListTabState();
}

class _SellerListTabState extends State<SellerListTab> {
  List<UserModel> _sellers = [];
  List<UserModel> _filteredSellers = [];
  TextEditingController _searchController = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSellers();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSellers = _sellers.where((s) {
        return s.name.toLowerCase().contains(query) || (s.area?.toLowerCase().contains(query) ?? false);
      }).toList();
    });
  }

  Future<void> _loadSellers() async {
    try {
      final sellers = await context.read<DatabaseService>().getSellers();
      if (mounted) {
        setState(() {
          _sellers = sellers;
          _filteredSellers = sellers;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access user for welcome name
    final authUser = context.watch<User?>(); 

    return Scaffold(
      backgroundColor: WashifyColors.background,
      body: Stack(
        children: [
          StreamBuilder<UserModel?>(
            stream: authUser != null ? context.read<DatabaseService>().getUserStream(authUser.uid) : Stream.value(null),
            builder: (context, snapshot) {
              final userModel = snapshot.data;
              return Column(
                children: [
                  GradientHeader(
                    title: 'Find Laundry', 
                    subtitle: 'Welcome, ${userModel?.name.split(' ')[0] ?? authUser?.displayName ?? "Student"}',
                    location: userModel?.area ?? 'Set Location',
                    height: 190,
                    bottomPadding: 75, 
                    titleFontSize: 26, 
                  ),
                  Expanded(child: Container()), 
                ],
              );
            }
          ),
          
          Positioned(
            top: 125, // 35% Overlap
            left: 20,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10), // Radius 10px
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search areas, sellers...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ),
          ),
          
          Positioned(
            top: 200, // Starts below search bar
            left: 0, 
            right: 0, 
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                  child: Text(
                    'Available Sellers',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
                  ),
                ),
                Expanded(
                  child: _loading
                      ? Center(child: CircularProgressIndicator())
                      : _filteredSellers.isEmpty
                          ? Center(child: Text('No sellers found.'))
                          : ListView.builder(
                              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                              itemCount: _filteredSellers.length,
                              itemBuilder: (context, index) {
                                return _buildSellerCard(context, _filteredSellers[index]);
                              },
                            ),
                ),
              ],
            ),
          ),

          // Profile Button (Positioned at Top Right)
          Positioned(
            top: 50,
            right: 24,
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => StudentProfileScreen()));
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
                child: Icon(Icons.person, color: Color(0xFF00B4DB), size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerCard(BuildContext context, UserModel seller) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Color(0xFF00B4DB),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      seller.name[0].toUpperCase(),
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(seller.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(seller.area ?? 'No Area', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                           Container(
                             padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                             decoration: BoxDecoration(color: Colors.yellow[100], borderRadius: BorderRadius.circular(6)),
                             child: Row(
                               children: [
                                 Icon(Icons.star, size: 12, color: Colors.orange),
                                 Text(' ${seller.rating ?? "N/A"}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange[800])),
                               ],
                             ),
                           ),
                           SizedBox(width: 6),
                           Text('(${seller.reviews ?? 0} reviews)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      )
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rs. ${seller.pricePerWash?.toStringAsFixed(0) ?? "10"}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
                    Text('/wash', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    if ((seller.discountPercent ?? 0) > 0)
                      Container(
                        margin: EdgeInsets.only(top: 4),
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          '${seller.discountPercent!.toStringAsFixed(0)}% OFF',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      )
                  ],
                )
              ],
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showOrderModal(context, seller),
                icon: Icon(Icons.checkroom, size: 20),
                label: Text('Place Order'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00B4DB),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showOrderModal(BuildContext context, UserModel seller) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: EdgeInsets.all(20),
        child: OrderModal(seller: seller),
      ),
    );
  }
}

class OrderModal extends StatefulWidget {
  final UserModel seller;
  OrderModal({required this.seller});

  @override
  _OrderModalState createState() => _OrderModalState();
}

class _OrderModalState extends State<OrderModal> {
  int _quantity = 1;
  bool _submitting = false;

  void _placeOrder() async {
    setState(() => _submitting = true);
    try {
      final authService = context.read<AuthService>();
      final dbService = context.read<DatabaseService>();
      final currentUser = await authService.getCurrentUser();

      if (currentUser == null) return;

      double price = widget.seller.pricePerWash ?? 10.0;
      double total = _quantity * price;

      OrderModel order = OrderModel(
        id: 'ORDER-${DateTime.now().millisecondsSinceEpoch}',
        studentId: currentUser.id,
        studentName: currentUser.name,
        sellerId: widget.seller.id,
        sellerName: widget.seller.name,
        status: 'Pending',
        items: [OrderItem(name: 'Wash Items', quantity: _quantity)],
        amount: total,
        date: DateTime.now().toIso8601String(),
      );

      await dbService.placeOrder(order);
      Navigator.pop(context);
      
      // Navigate to Orders Tab (index 1)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order Placed!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double price = widget.seller.pricePerWash ?? 10.0;
    double discountPercent = widget.seller.discountPercent ?? 0;
    int minOrder = widget.seller.minOrderForDiscount ?? 0;
    
    bool isDiscountApplied = discountPercent > 0 && _quantity >= minOrder;
    double subtotal = _quantity * price;
    double discountAmount = isDiscountApplied ? (subtotal * discountPercent / 100) : 0;
    double total = subtotal - discountAmount;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Place Order', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close)),
            ],
          ),
          SizedBox(height: 24),
          Text('Service Provider', style: TextStyle(color: Colors.grey)),
          SizedBox(height: 4),
          Text(widget.seller.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 24),
          
          Text('Number of Suits', style: TextStyle(fontSize: 16)),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.checkroom, color: Colors.grey),
                SizedBox(width: 16),
                Text('$_quantity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() { if(_quantity > 1) _quantity--; }), 
                        icon: Icon(Icons.remove, size: 20, color: Colors.grey[700]),
                        constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                      Container(width: 1, height: 20, color: Colors.grey[200]),
                      IconButton(
                        onPressed: () => setState(() => _quantity++), 
                        icon: Icon(Icons.add, size: 20, color: WashifyColors.primary),
                        constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (discountPercent > 0)
             Padding(
               padding: const EdgeInsets.only(top: 8.0),
               child: Text(
                 isDiscountApplied 
                   ? 'Discount Applied: ${discountPercent.toStringAsFixed(0)}% OFF' 
                   : 'Order $minOrder+ suits to get ${discountPercent.toStringAsFixed(0)}% OFF',
                 style: TextStyle(
                   color: isDiscountApplied ? Colors.green : Colors.orange,
                   fontSize: 12, 
                   fontWeight: FontWeight.bold
                 ),
               ),
             ),

          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: WashifyColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price per suit', style: TextStyle(color: Colors.grey[600])),
                    Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rs. ${price.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold)),
                    if (isDiscountApplied)
                      Text(
                        'Rs. ${subtotal.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 14, decoration: TextDecoration.lineThrough, color: Colors.grey),
                      ),
                    Text('Rs. ${total.toStringAsFixed(0)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 24),
          ElevatedButton(
            onPressed: _submitting ? null : _placeOrder,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Color(0xFF00B4DB), // Matches other buttons
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: _submitting ? CircularProgressIndicator(color: Colors.white) : Text('Confirm Order', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          )
        ],
      ),
    );
  }
}
