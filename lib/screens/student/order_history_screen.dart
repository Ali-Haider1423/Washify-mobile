import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../../widgets/gradient_header.dart';
import '../../widgets/fade_in_slide.dart';
import '../../widgets/scale_button.dart';
import '../../widgets/modern_card.dart';
import '../../widgets/modern_button.dart';
import '../../theme.dart';
import 'student_profile.dart';
import '../../widgets/order_details_dialog.dart';

class OrderHistoryScreen extends StatefulWidget {
  @override
  _OrderHistoryScreenState createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _filterStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    
    if (user == null) return Center(child: Text('Please login'));

    return Scaffold(
      backgroundColor: WashifyColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: StreamBuilder<UserModel?>(
              stream: context.read<DatabaseService>().getUserStream(user.uid),
              builder: (context, snapshot) {
                final userModel = snapshot.data;
                return GradientHeader(
                  title: 'Your Orders',
                  subtitle: 'Track your laundry',
                  location: userModel?.area ?? 'Set Location',
                  height: 190,
                  bottomPadding: 50,
                );
              }
            ),
          ),
          StreamBuilder<List<OrderModel>>(
            stream: context.read<DatabaseService>().getOrdersStream(user.uid, 'student'),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
              
              final orders = snapshot.data ?? [];
              final filteredOrders = _filterStatus == 'All' 
                  ? orders 
                  : orders.where((o) => o.status == _filterStatus).toList();

              if (filteredOrders.isEmpty) {
                 return Positioned.fill(
                   top: 150,
                   child: Center(child: Text('No ${_filterStatus == 'All' ? '' : _filterStatus} orders found.')),
                 );
              }

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(20, 125, 20, 100), // 35% Overlap + Bottom Navbar Space
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = filteredOrders[index];


// ... (existing imports)

// Inside build method -> ModernCard
                  return FadeInSlide(
                    delay: index * 0.1, // Staggered animation
                    child: ModernCard(
                      onTap: () => showDialog(
                        context: context, 
                        builder: (_) => OrderDetailsDialog(order: order, isSeller: false)
                      ),
                      margin: EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Order ${order.id.split('-').last}', 
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      _getItemSummary(order.items),
                                      style: TextStyle(fontSize: 12, color: Colors.grey),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (order.status == 'Completed' && !order.isStudentConfirmed)
                                      ? Colors.purple[50]
                                      : _getStatusBgColor(order.status),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  (order.status == 'Completed' && !order.isStudentConfirmed)
                                      ? 'Confirmation Pending'
                                      : order.status,
                                  style: TextStyle(
                                    color: (order.status == 'Completed' && !order.isStudentConfirmed)
                                        ? Colors.purple
                                        : _getStatusTextColor(order.status),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Ordered On', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                  SizedBox(height: 2),
                                  Text(order.date.substring(0, 10), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('Service Provider', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                  SizedBox(height: 2),
                                  Text(order.sellerName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                ],
                              )
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            child: Divider(color: Colors.grey[100], height: 1),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Total Amount', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  Text('Rs. ${order.amount.toStringAsFixed(0)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
                                ],
                              ),
                              if (order.status == 'Completed')
                                 if (!order.isStudentConfirmed)
                                   ScaleButton(
                                     onTap: () => context.read<DatabaseService>().confirmOrderReceipt(order.id),
                                     child: Container(
                                       padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                       decoration: BoxDecoration(
                                         color: Colors.green, // Distinct color for confirmation
                                         borderRadius: BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.green.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: Offset(0, 4)
                                            )
                                          ]
                                       ),
                                       child: Text('Confirm Receipt', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                     ),
                                   )
                                 else if (order.rating == null)
                                   ScaleButton(
                                     onTap: () => _showRateDialog(context, order),
                                     child: Container(
                                       padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                       decoration: BoxDecoration(
                                         color: WashifyColors.primary,
                                         borderRadius: BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: WashifyColors.primary.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: Offset(0, 4)
                                            )
                                          ]
                                       ),
                                       child: Text('Rate Service', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                     ),
                                   )
                                 else
                                   Row(
                                     children: [
                                       Icon(Icons.star, color: Colors.amber, size: 20),
                                       SizedBox(width: 4),
                                       Text(order.rating!.toStringAsFixed(1), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                     ],
                                   )
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          
          // Profile Button
          Positioned(
            top: 50,
            right: 20,
            child: GestureDetector(
               onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudentProfileScreen())),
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

          // Filter Button
          Positioned(
            top: 50,
            right: 75, // Left of profile button
            child: PopupMenuButton<String>(
              color: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              offset: Offset(0, 45), // Push menu down slightly
              onSelected: (value) => setState(() => _filterStatus = value),
              itemBuilder: (context) => [
                PopupMenuItem(value: 'All', child: Text('All Orders')),
                PopupMenuItem(value: 'Pending', child: Text('Pending')),
                PopupMenuItem(value: 'In Progress', child: Text('In Progress')),
                PopupMenuItem(value: 'Completed', child: Text('Completed')),
              ],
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
                child: Icon(Icons.filter_list, color: WashifyColors.primary, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRateDialog(BuildContext context, OrderModel order) {
    double _rating = 5.0;
    TextEditingController _reviewController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              insetPadding: EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Rate Your Experience', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('How was the service provided by ${order.sellerName}?', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () => setState(() => _rating = index + 1.0),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              index < _rating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 40,
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 24),
                    TextField(
                      controller: _reviewController,
                      maxLines: 3,
                      decoration: InputDecoration(
                         hintText: 'Write a review (optional)...',
                         filled: true,
                         fillColor: Colors.grey[50],
                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await context.read<DatabaseService>().submitOrderRating(
                            order.id, 
                            order.sellerId, 
                            _rating, 
                            _reviewController.text
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Thank you for your rating!')));
                        },
                         style: ElevatedButton.styleFrom(
                           backgroundColor: WashifyColors.primary,
                           foregroundColor: Colors.white,
                           padding: EdgeInsets.symmetric(vertical: 16),
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                         ),
                        child: Text('Submit Rating', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    )
                  ],
                ),
              ),
            );
          }
        );
      }
    );
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Pending': return Color(0xFFFFF4E5); // Orange Light
      case 'In Progress': return Color(0xFFE3F2FD); // Blue Light
      case 'Completed': return Color(0xFFE8F5E9); // Green Light
      default: return Colors.grey[100]!;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange[800]!;
      case 'In Progress': return Colors.blue[800]!;
      case 'Completed': return Colors.green[800]!;
      default: return Colors.grey[800]!;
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
}
