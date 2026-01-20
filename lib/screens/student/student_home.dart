import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import '../../models/order_model.dart';
import '../chat/chat_list_screen.dart';
import 'order_history_screen.dart';
import '../../widgets/gradient_header.dart';
import '../../widgets/gradient_header.dart';
import '../../widgets/fade_in_slide.dart';
import '../../widgets/scale_button.dart';
import '../../widgets/modern_card.dart';
import '../../widgets/modern_button.dart';
import '../../theme.dart';
import '../auth/login_screen.dart';
import 'student_profile.dart';
import '../../widgets/seller_details_dialog.dart';

import 'dart:ui'; // Added for Glassmorphism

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
      extendBody: true, // Content scrolls behind nav bar
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.transparent, // Container transparent
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 25, offset: Offset(0, -5))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              color: Colors.white.withOpacity(0.7), // 70% opacity (30% transparency)
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) => setState(() => _currentIndex = index),
                backgroundColor: Colors.transparent, // Transparent to show blur
                selectedItemColor: WashifyColors.primary,
                unselectedItemColor: Colors.grey,
                showUnselectedLabels: true,
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                items: [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined, shadows: [Shadow(color: Colors.black.withOpacity(0.6), blurRadius: 12, offset: Offset(0, 6))]),
                    activeIcon: Icon(Icons.home, shadows: [Shadow(color: Colors.black.withOpacity(0.6), blurRadius: 12, offset: Offset(0, 6))]),
                    label: 'Home'
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.inventory_2_outlined, shadows: [Shadow(color: Colors.black.withOpacity(0.6), blurRadius: 12, offset: Offset(0, 6))]),
                    activeIcon: Icon(Icons.inventory_2, shadows: [Shadow(color: Colors.black.withOpacity(0.6), blurRadius: 12, offset: Offset(0, 6))]),
                    label: 'Orders'
                  ),
                  BottomNavigationBarItem(
                    icon: StreamBuilder<int>(
                      stream: context.read<DatabaseService>().getUnreadChatsCountStream(context.read<User?>()?.uid ?? ''),
                      builder: (context, snapshot) {
                        int count = snapshot.data ?? 0;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(Icons.chat_bubble_outline, shadows: [Shadow(color: Colors.black.withOpacity(0.6), blurRadius: 12, offset: Offset(0, 6))]),
                            if (count > 0)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                  child: Text('', style: TextStyle(fontSize: 0)), // Just a dot
                                ),
                              )
                          ],
                        );
                      }
                    ),
                    activeIcon: Icon(Icons.chat_bubble, shadows: [Shadow(color: Colors.black.withOpacity(0.6), blurRadius: 12, offset: Offset(0, 6))]),
                    label: 'Chats'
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

class SellerListTab extends StatefulWidget {
  @override
  _SellerListTabState createState() => _SellerListTabState();
}

class _SellerListTabState extends State<SellerListTab> {
  List<UserModel> _sellers = [];
  List<UserModel> _filteredSellers = [];
  TextEditingController _searchController = TextEditingController();
  bool _loading = true;
  bool _isSearchVisible = false;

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
    final authUser = context.watch<User?>(); 

    return Scaffold(
      backgroundColor: WashifyColors.background,
      body: Stack(
        children: [
          // Header Layer
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: StreamBuilder<UserModel?>(
              stream: authUser != null ? context.read<DatabaseService>().getUserStream(authUser.uid) : Stream.value(null),
              builder: (context, snapshot) {
                final userModel = snapshot.data;
                return GradientHeader(
                  title: 'Find Laundry',
                  subtitle: 'Hello, ${userModel?.name.split(' ')[0] ?? authUser?.displayName ?? "Student"}',
                  location: userModel?.area ?? 'Set Location',
                  height: 190,
                  bottomPadding: 50,
                );
              }
            ),
          ),

          // Content Layer
          Column(
            children: [
               // Animated Search Bar
               AnimatedContainer(
                 duration: Duration(milliseconds: 300),
                 curve: Curves.easeInOut,
                 height: _isSearchVisible ? 80 : 0,
                 margin: _isSearchVisible ? EdgeInsets.only(top: 120, left: 24, right: 24) : EdgeInsets.zero,
                 child: _isSearchVisible 
                   ? Center(
                       child: ModernCard(
                         padding: EdgeInsets.symmetric(horizontal: 16),
                         borderRadius: 16,
                         child: TextField(
                           controller: _searchController,
                           autofocus: true,
                           decoration: InputDecoration(
                             hintText: 'Search Sellers by location',
                             prefixIcon: Icon(Icons.search, color: WashifyColors.primary),
                             suffixIcon: IconButton(
                               icon: Icon(Icons.close, color: Colors.grey),
                               onPressed: () {
                                 _searchController.clear();
                                 setState(() => _isSearchVisible = false);
                               }
                             ),
                             border: InputBorder.none,
                             enabledBorder: InputBorder.none,
                             focusedBorder: InputBorder.none,
                             contentPadding: EdgeInsets.symmetric(vertical: 14),
                           ),
                         ),
                       ),
                     )
                   : SizedBox.shrink(),
               ),

              Expanded(
                child: _loading
                    ? Center(child: CircularProgressIndicator())
                    : _filteredSellers.isEmpty
                        ? Center(child: Padding(padding: EdgeInsets.only(top: 50), child: Text('No sellers found.')))
                        : ListView.builder(
                            padding: EdgeInsets.fromLTRB(20, _isSearchVisible ? 20 : 155, 20, 100), // Sufficient bottom padding
                            itemCount: _filteredSellers.length,
                            itemBuilder: (context, index) {
                              return _buildSellerCard(context, _filteredSellers[index]);
                            },
                          ),
              ),
            ],
          ),

          // Header Buttons (Top Right)
          Positioned(
            top: 50,
            right: 20,
            child: Row(
              children: [
                GestureDetector(
                   onTap: () {
                     setState(() {
                       _isSearchVisible = !_isSearchVisible;
                       if (!_isSearchVisible) _searchController.clear();
                     });
                   },
                   child: Container(
                     width: 40, height: 40,
                     decoration: BoxDecoration(
                       color: Colors.white,
                       shape: BoxShape.circle,
                       boxShadow: [
                         BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: Offset(0, 4))
                       ],
                     ),
                     child: Icon(
                       _isSearchVisible ? Icons.close : Icons.search, 
                       color: WashifyColors.primary, 
                       size: 24
                     ),
                   ),
                ),
                SizedBox(width: 12),
                GestureDetector(
                   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudentProfileScreen())),
                   child: Container(
                     width: 40, height: 40,
                     decoration: BoxDecoration(
                       color: Colors.white,
                       shape: BoxShape.circle,
                       boxShadow: [
                         BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: Offset(0, 4))
                       ],
                     ),
                     child: Icon(Icons.person, color: WashifyColors.primary, size: 24),
                   ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }



// ... (inside _buildSellerCard)
  Widget _buildSellerCard(BuildContext context, UserModel seller) {
    return FadeInSlide(
      delay: 0.1,
      child: ModernCard(
        onTap: () => showDialog(
          context: context,
          builder: (_) => SellerDetailsDialog(seller: seller),
        ),
        margin: EdgeInsets.only(bottom: 12), // Reduced margin
        padding: EdgeInsets.all(12), // Reduced padding
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 50, // Reduced Avatar size
                  height: 50,
                  decoration: BoxDecoration(
                    color: Color(0xFF00B4DB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      seller.name.isNotEmpty ? seller.name[0].toUpperCase() : '?',
                      style: GoogleFonts.outfit(
                        fontSize: 20, // Reduced font size
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00B4DB),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Expanded(child: Text(seller.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))), // Reduced font size
                           if ((seller.discountPercent ?? 0) > 0)
                             _buildDiscountBadge(seller)
                         ],
                       ),
                       SizedBox(height: 2), // Tighter spacing
                       Row(
                         children: [
                           Icon(Icons.location_on, size: 12, color: Colors.grey),
                           SizedBox(width: 4),
                           Text((seller.area?.isNotEmpty ?? false) ? seller.area! : "No Area", style: TextStyle(color: Colors.grey, fontSize: 12)),
                         ],
                       ),
                       SizedBox(height: 2), // Tighter spacing
                        Row(
                         children: [
                           Icon(Icons.star, size: 14, color: Colors.amber),
                           SizedBox(width: 4),
                           Text((seller.rating ?? 0.0).toStringAsFixed(1), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                           Text(' (${seller.reviews ?? 0})', style: TextStyle(color: Colors.grey, fontSize: 12)),
                         ],
                       ),
                       if (seller.deliveryTime != null) ...[
                          SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.access_time_filled, size: 12, color: Colors.teal),
                              SizedBox(width: 4),
                              Text(seller.deliveryTime!, style: TextStyle(fontSize: 12, color: Colors.teal, fontWeight: FontWeight.w500)),
                            ],
                          )
                       ]
                    ],
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0), // Reduced divider padding
              child: Divider(color: Colors.grey[100], height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("STARTING FROM", style: TextStyle(fontSize: 9, color: Colors.grey, letterSpacing: 1)),
                    Text("Rs. ${seller.pricePerWash}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
                  ],
                )
              ],
            ),
            SizedBox(height: 12), // Reduced spacing
            FractionallySizedBox(
              widthFactor: 0.8,
              child: ModernButton(
                text: "Place Order",
                icon: Icons.checkroom,
                padding: EdgeInsets.symmetric(vertical: 10), // Slightly reduced button padding
                onPressed: () => _showOrderModal(context, seller),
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


  Widget _buildDiscountBadge(UserModel seller) {
    String? expiryText;
    if (seller.discountExpiry != null) {
      final expiry = DateTime.tryParse(seller.discountExpiry!);
      if (expiry != null) {
        final diff = expiry.difference(DateTime.now());
        if (diff.isNegative) return SizedBox.shrink(); // Expired description
        
        if (diff.inDays > 0) {
          expiryText = "Ends in ${diff.inDays}d";
        } else {
          expiryText = "Ends in ${diff.inHours}h ${diff.inMinutes % 60}m";
        }
      }
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${seller.discountPercent!.toStringAsFixed(0)}% OFF', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
          if (expiryText != null) ...[
            SizedBox(width: 4),
            Icon(Icons.timer, size: 10, color: Colors.red),
            SizedBox(width: 2),
            Text(expiryText, style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.w500)),
          ]
        ],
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
  // Quantities for each item
  Map<String, int> _quantities = {
    'Shirt': 0,
    'Pant': 0,
    'Eastern': 0,
  };
  
  bool _isDelivery = false;
  bool _submitting = false;

  void _placeOrder() async {
    // Validate at least one item
    int totalItems = _quantities.values.fold(0, (sum, val) => sum + val);
    if (totalItems == 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please select at least one item.')));
      return;
    }

    setState(() => _submitting = true);
    try {
      final authService = context.read<AuthService>();
      final dbService = context.read<DatabaseService>();
      final currentUser = await authService.getCurrentUser();

      if (currentUser == null) return;

      // Get Prices
      Map<String, double> itemPrices = widget.seller.itemPrices ?? {
         'Shirt': widget.seller.pricePerWash ?? 10,
         'Pant': widget.seller.pricePerWash ?? 10,
         'Eastern': widget.seller.pricePerWash ?? 10,
      };

      // Calculate Subtotal
      double subtotal = 0;
      List<OrderItem> orderItems = [];
      _quantities.forEach((key, qty) {
        if (qty > 0) {
          double price = itemPrices[key] ?? (widget.seller.pricePerWash ?? 10);
          subtotal += (qty * price);
          orderItems.add(OrderItem(name: key, quantity: qty));
        }
      });

      // Discount Logic
      double discountPercent = widget.seller.discountPercent ?? 0;
      int minOrder = widget.seller.minOrderForDiscount ?? 0;
      
      bool isExpired = false;
        if (widget.seller.discountExpiry != null) {
        final expiry = DateTime.tryParse(widget.seller.discountExpiry!);
        if (expiry != null && expiry.isBefore(DateTime.now())) {
          isExpired = true;
        }
      }

      bool isDiscountApplied = !isExpired && discountPercent > 0 && totalItems >= minOrder;
      double discountAmount = isDiscountApplied ? (subtotal * discountPercent / 100) : 0;
      
      double deliveryCharge = widget.seller.deliveryCharges ?? 0.0;
      double total = subtotal - discountAmount;
      if (_isDelivery) {
        total += deliveryCharge;
      }

      OrderModel order = OrderModel(
        id: 'ORDER-${DateTime.now().millisecondsSinceEpoch}',
        studentId: currentUser.id,
        studentName: currentUser.name,
        sellerId: widget.seller.id,
        sellerName: widget.seller.name,
        status: 'Pending',
        items: orderItems,
        amount: total,
        originalAmount: isDiscountApplied ? (subtotal + (_isDelivery ? deliveryCharge : 0)) : null,
        isDelivery: _isDelivery,
        deliveryCharge: _isDelivery ? deliveryCharge : 0.0,
        date: DateTime.now().toIso8601String(),
      );

      await dbService.placeOrder(order);
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order Placed!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Prices
    Map<String, double> itemPrices = widget.seller.itemPrices ?? {
       'Shirt': widget.seller.pricePerWash ?? 10,
       'Pant': widget.seller.pricePerWash ?? 10,
       'Eastern': widget.seller.pricePerWash ?? 10,
    };

    // Totals Calculation
    double subtotal = 0;
    int totalCount = 0;
    _quantities.forEach((key, qty) {
       double price = itemPrices[key] ?? (widget.seller.pricePerWash ?? 10);
       subtotal += (qty * price);
       totalCount += qty;
    });

    double discountPercent = widget.seller.discountPercent ?? 0;
    int minOrder = widget.seller.minOrderForDiscount ?? 0;
    bool isDiscountApplied = discountPercent > 0 && totalCount >= minOrder;
    
    double discountAmount = isDiscountApplied ? (subtotal * discountPercent / 100) : 0;
    double total = subtotal - discountAmount;
    if (_isDelivery) {
      total += (widget.seller.deliveryCharges ?? 0);
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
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
              Text('Select Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
              SizedBox(height: 16),
              
              _buildItemRow('Shirt', itemPrices['Shirt'] ?? 0),
              SizedBox(height: 12),
              _buildItemRow('Pant', itemPrices['Pant'] ?? 0), // Keeping consistent key 'Pant'
              SizedBox(height: 12),
              _buildItemRow('Eastern', itemPrices['Eastern'] ?? 0),

              if (discountPercent > 0)
                 Padding(
                   padding: const EdgeInsets.only(top: 16.0),
                   child: Text(
                     isDiscountApplied 
                       ? 'Discount Applied: ${discountPercent.toStringAsFixed(0)}% OFF' 
                       : 'Order $minOrder+ items to get ${discountPercent.toStringAsFixed(0)}% OFF',
                     style: TextStyle(
                       color: isDiscountApplied ? Colors.green : Colors.orange,
                       fontSize: 12, 
                       fontWeight: FontWeight.bold
                     ),
                   ),
                 ),

              SizedBox(height: 24),
              
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _isDelivery ? WashifyColors.primary : Colors.grey[200]!, width: _isDelivery ? 2 : 1),
                ),
                child: SwitchListTile(
                  value: _isDelivery,
                  onChanged: (val) => setState(() => _isDelivery = val),
                  activeColor: WashifyColors.primary,
                  title: Text('Start Delivery Service', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    widget.seller.deliveryCharges != null && widget.seller.deliveryCharges! > 0 
                     ? 'pickup and drop-off (+ Rs. ${widget.seller.deliveryCharges!.toStringAsFixed(0)})\nEst. Time: ${widget.seller.deliveryTime ?? "Standard"}'
                     : 'pickup and drop-off (Free)\nEst. Time: ${widget.seller.deliveryTime ?? "Standard"}',
                    style: TextStyle(color: _isDelivery ? WashifyColors.primary : Colors.grey, fontSize: 12)
                  ),
                  secondary: Icon(Icons.local_shipping, color: _isDelivery ? WashifyColors.primary : Colors.grey),
                  contentPadding: EdgeInsets.zero,
                ),
              ),

              SizedBox(height: 24),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: WashifyColors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal', style: TextStyle(color: Colors.grey[600])),
                        Text('Rs. ${subtotal.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (isDiscountApplied)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Discount', style: TextStyle(color: Colors.green)),
                            Text('- Rs. ${discountAmount.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                          ],
                        ),
                      ),
                    if (_isDelivery)
                      Padding(
                         padding: const EdgeInsets.only(top: 8.0),
                         child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Delivery', style: TextStyle(color: Colors.grey[600])),
                              Text('Rs. ${(widget.seller.deliveryCharges ?? 0).toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                         ),
                      ),
                    SizedBox(height: 12),
                    Divider(),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
                        Text('Rs. ${total.toStringAsFixed(0)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),
              ModernButton(
                text: 'Confirm Order',
                isLoading: _submitting,
                onPressed: _placeOrder,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemRow(String key, double price) {
    int qty = _quantities[key] ?? 0;
    
    // Display Label map
    Map<String, String> labels = {
      'Shirt': 'Shirt',
      'Pant': 'Pant/Trouser',
      'Eastern': 'Eastern Wear',
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50], // Light background
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(labels[key] ?? key, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Rs. ${price.toStringAsFixed(0)}', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => setState(() { if(qty > 0) _quantities[key] = qty - 1; }), 
                  icon: Icon(Icons.remove, size: 20, color: Colors.grey[700]),
                  constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                ),
                Container(width: 1, height: 20, color: Colors.grey[200]),
                Container(
                  width: 30, 
                  alignment: Alignment.center,
                  child: Text('$qty', style: TextStyle(fontWeight: FontWeight.bold))
                ),
                Container(width: 1, height: 20, color: Colors.grey[200]),
                IconButton(
                  onPressed: () => setState(() => _quantities[key] = qty + 1), 
                  icon: Icon(Icons.add, size: 20, color: WashifyColors.primary),
                  constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
