import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../services/database_service.dart';
import '../../theme.dart';
import '../../widgets/modern_card.dart';
import '../../widgets/modern_button.dart';
import '../../widgets/fade_in_slide.dart';
import '../../widgets/order_details_dialog.dart';

class SellerOrderCard extends StatefulWidget {
  final OrderModel order;
  
  const SellerOrderCard({Key? key, required this.order}) : super(key: key);

  @override
  _SellerOrderCardState createState() => _SellerOrderCardState();
}

class _SellerOrderCardState extends State<SellerOrderCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _sizeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600), // Slightly longer for 2-step animation
      vsync: this,
    );
    
    // Step 1: Slide and Fade Out (0% - 60% of time)
    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1.5, 0.0), // Slide out to the right
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(0.0, 0.6, curve: Curves.easeOut), 
    ));

    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    // Step 2: Collapse Height (60% - 100% of time)
    _sizeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(0.6, 1.0, curve: Curves.easeOut),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleStatusUpdate() async {
    // Start Animation
    await _controller.forward();
    
    // Update Database
    String newStatus = widget.order.status == 'Pending' ? 'In Progress' : 'Completed';
    if (mounted) {
      await context.read<DatabaseService>().updateOrderStatus(widget.order.id, newStatus);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'In Progress': return Colors.blue;
      case 'Completed': return Colors.green;
      default: return Colors.grey;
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

  @override
  Widget build(BuildContext context) {
    // SizeTransition clips by default, which is fine because we only shrink AFTER the slide is done (and opacity is 0)
    return SizeTransition(
      sizeFactor: _sizeAnimation,
      axis: Axis.vertical,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _offsetAnimation,
          child: FadeInSlide( // Initial Entry Animation
            delay: 0.1,
            child: ModernCard(
            onTap: () => showDialog(
              context: context,
              builder: (_) => OrderDetailsDialog(order: widget.order, isSeller: true),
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
                          Text('Order #${widget.order.id.split('-').last}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 4),
                          Text('${_getItemSummary(widget.order.items)} • ${widget.order.date.length > 10 ? widget.order.date.substring(0, 10) : ""}', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: (widget.order.status == 'Completed' && !widget.order.isStudentConfirmed) 
                            ? Colors.purple.withOpacity(0.1) 
                            : _getStatusColor(widget.order.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        (widget.order.status == 'Completed' && !widget.order.isStudentConfirmed)
                            ? 'Waiting Confirmation'
                            : widget.order.status,
                        style: TextStyle(
                          color: (widget.order.status == 'Completed' && !widget.order.isStudentConfirmed)
                            ? Colors.purple
                            : _getStatusColor(widget.order.status), 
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
                               widget.order.studentName, 
                               style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                               overflow: TextOverflow.ellipsis,
                             ),
                           ),
                         ],
                       ),
                     ),
                     SizedBox(width: 8),
                     Text('Rs. ${widget.order.amount.toStringAsFixed(0)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
                  ],
                ),
                if (widget.order.status != 'Completed') ...[
                  SizedBox(height: 16),
                  FractionallySizedBox(
                    widthFactor: 0.8,
                    child: ModernButton(
                      text: widget.order.status == 'Pending' ? 'Accept Order' : 'Mark Completed',
                      color: widget.order.status == 'Pending' ? Colors.orange : Color(0xFF00C853),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      onPressed: _handleStatusUpdate,
                    ),
                  )
                ]
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
