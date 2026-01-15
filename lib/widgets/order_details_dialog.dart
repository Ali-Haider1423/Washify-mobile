import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../theme.dart';

class OrderDetailsDialog extends StatelessWidget {
  final OrderModel order;
  final bool isSeller;

  const OrderDetailsDialog({
    Key? key,
    required this.order,
    this.isSeller = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order Details',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      color: _getStatusColor(order.status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),

            // Order Info
            _buildInfoRow(Icons.receipt_long, 'Order ID', '#${order.id.split('-').last}'),
            SizedBox(height: 12),
            _buildInfoRow(Icons.calendar_today, 'Date', order.date.substring(0, 10)),
            SizedBox(height: 12),
            _buildInfoRow(
              isSeller ? Icons.person : Icons.store,
              isSeller ? 'Customer' : 'Service Provider',
              isSeller ? order.studentName : order.sellerName,
            ),
            
            SizedBox(height: 24),
            Divider(height: 1),
            SizedBox(height: 16),
            
            // Items Header
            Text(
              'Items',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: WashifyColors.textDark),
            ),
            SizedBox(height: 12),
            
            // Items List
            Container(
              constraints: BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: Column(
                  children: order.items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.name, style: TextStyle(fontSize: 14)),
                        Text('x${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  )).toList(),
                ),
              ),
            ),
            
             SizedBox(height: 16),
             SizedBox(height: 16),
             if (order.isDelivery) ...[
               Divider(height: 1),
               SizedBox(height: 12),
               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Row(
                     children: [
                       Icon(Icons.local_shipping, size: 16, color: Colors.purple),
                       SizedBox(width: 8),
                       Text('Delivery Charge', style: TextStyle(color: Colors.grey, fontSize: 14)),
                     ],
                   ),
                   Text(
                     order.deliveryCharge > 0 ? '+ Rs. ${order.deliveryCharge.toStringAsFixed(0)}' : 'Free',
                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                   ),
                 ],
               ),
               SizedBox(height: 12),
             ],
             Divider(height: 1),
             SizedBox(height: 16),

             // Total
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.end,
                   children: [
                     if (order.originalAmount != null && order.originalAmount! > order.amount)
                       Text(
                         'Rs. ${order.originalAmount!.toStringAsFixed(0)}',
                         style: TextStyle(fontSize: 14, decoration: TextDecoration.lineThrough, color: Colors.grey),
                       ),
                     Text(
                       'Rs. ${order.amount.toStringAsFixed(0)}',
                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: WashifyColors.primary),
                     ),
                   ],
                 ),
               ],
             ),
             
             SizedBox(height: 24),
             SizedBox(
               width: double.infinity,
               child: ElevatedButton(
                 onPressed: () => Navigator.pop(context),
                 style: ElevatedButton.styleFrom(
                   backgroundColor: WashifyColors.primary,
                   foregroundColor: Colors.white,
                   padding: EdgeInsets.symmetric(vertical: 16),
                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                 ),
                 child: Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
               ),
             )
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        )
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'In Progress': return Colors.blue;
      case 'Completed': return Colors.green;
      default: return Colors.grey;
    }
  }
}
