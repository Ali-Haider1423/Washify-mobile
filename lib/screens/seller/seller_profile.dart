import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../theme.dart';
import '../../widgets/gradient_header.dart';
import '../auth/login_screen.dart';

class SellerProfileScreen extends StatefulWidget {
  @override
  _SellerProfileScreenState createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WashifyColors.background,
      body: FutureBuilder<UserModel?>(
        future: context.read<AuthService>().getCurrentUser().then((u) => 
          u != null ? context.read<DatabaseService>().getUser(u.id) : null), // Use Stream if preferred but Future is ok for loading once
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          
          return Stack(
            children: [
               Column(
                children: [
                  GradientHeader(
                    title: 'My Profile',
                    subtitle: 'Manage account & settings',
                    height: 190,
                    bottomPadding: 50,
                  ),
                  Expanded(child: Container()),
                ],
               ),
               
               if (user != null)
                 Positioned.fill(
                   top: 125,
                   child: SingleChildScrollView(
                     padding: EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                     child: Column(
                       children: [
                         _buildProfileHeader(user),
                         SizedBox(height: 24),
                         _buildDiscountCard(context, user),
                         SizedBox(height: 24),
                         _buildLogoutButton(context),
                         SizedBox(height: 40),
                       ],
                     ),
                   ),
                 )
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
           CircleAvatar(
             radius: 40,
             backgroundColor: WashifyColors.primary.withOpacity(0.1),
             child: Text(user.name[0].toUpperCase(), style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: WashifyColors.primary)),
           ),
           SizedBox(height: 16),
           Text(user.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
           SizedBox(height: 4),
           Text(user.email, style: TextStyle(color: Colors.grey)),
           SizedBox(height: 8),
           Container(
             padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
             decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
             child: Text('Verified Seller', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
           )
        ],
      ),
    );
  }

  Widget _buildDiscountCard(BuildContext context, UserModel user) {
    // Use StreamBuilder inside the card to make updates reactive
    return StreamBuilder<UserModel?>(
      stream: context.read<DatabaseService>().getUserStream(user.id),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? user;
        double discount = userData.discountPercent ?? 0;
        int minOrder = userData.minOrderForDiscount ?? 0;
        bool hasDiscount = discount > 0;

        return Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: Offset(0, 5))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.local_offer, color: Colors.orange),
                      ),
                      SizedBox(width: 16),
                      Text('Discount Offer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
                    ],
                  ),
                  TextButton(
                    onPressed: () => _showDiscountDialog(context, userData.id, discount, minOrder),
                    child: Text('Edit', style: TextStyle(color: WashifyColors.primary)),
                  )
                ],
              ),
              Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(height: 1)),
              if (hasDiscount)
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Discount Value', style: TextStyle(color: Colors.grey)),
                        Text('${discount.toStringAsFixed(0)}% OFF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Min. Order Requirement', style: TextStyle(color: Colors.grey)),
                        Text('$minOrder Suits', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ],
                )
              else
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Text('No active discount offer.\nTap Edit to create one.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                  ),
                ),
            ],
          ),
        );
      }
    );
  }

  void _showDiscountDialog(BuildContext context, String uid, double currentDiscount, int currentMin) {
    TextEditingController discountController = TextEditingController(text: currentDiscount > 0 ? currentDiscount.toStringAsFixed(0) : '');
    TextEditingController minOrderController = TextEditingController(text: currentMin > 0 ? currentMin.toString() : '');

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Setup Discount', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
              SizedBox(height: 8),
              Text('Offer a discount to attract more students given a minimum order size.', style: TextStyle(color: Colors.grey, fontSize: 13)),
              SizedBox(height: 24),
              
              Text('Discount Percentage (%)', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
                child: TextField(
                  controller: discountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'e.g. 20', contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none, suffixText: '%'
                  ),
                ),
              ),
              
              SizedBox(height: 16),
              
              Text('Minimum Order (Suits)', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
                child: TextField(
                  controller: minOrderController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'e.g. 10', contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none, suffixText: 'Suits'
                  ),
                ),
              ),

              SizedBox(height: 32),
              
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16)),
                      child: Text('Cancel', style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: WashifyColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          double percent = double.tryParse(discountController.text) ?? 0;
                          int minOrder = int.tryParse(minOrderController.text) ?? 0;
                          await context.read<DatabaseService>().updateUserDiscount(uid, percent, minOrder);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text('Save Offer', style: TextStyle(fontWeight: FontWeight.bold)),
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

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: () async {
          await context.read<AuthService>().signOut();
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
        },
        icon: Icon(Icons.logout, color: Colors.red),
        label: Text('Log Out', style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.red.withOpacity(0.05),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}
