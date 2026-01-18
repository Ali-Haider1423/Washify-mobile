import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../theme.dart';
import '../../widgets/gradient_header.dart';
import '../auth/login_screen.dart';
import '../../widgets/modern_card.dart';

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
               // Header Layer
               Positioned(
                 top: 0,
                 left: 0,
                 right: 0,
                 child: GradientHeader(
                   title: 'My Profile',
                   subtitle: 'Manage account & settings',
                   height: 190,
                   bottomPadding: 50,
                   onBack: () => Navigator.pop(context),
                 ),
               ),
               
               // Content Layer
               if (user != null)
                 Positioned.fill(
                   child: SingleChildScrollView(
                     padding: EdgeInsets.fromLTRB(24, 140, 24, 24), // Top padding pushes content down
                     child: Column(
                       children: [
                         _buildProfileHeader(user),
                         SizedBox(height: 24),
                         _buildPriceCard(context, user),
                         SizedBox(height: 24),
                         _buildDiscountCard(context, user),
                         SizedBox(height: 24),
                         _buildDeliveryCard(context, user),
                         SizedBox(height: 24),
                         _buildDeliveryTimeCard(context, user),
                         SizedBox(height: 24),
                         _buildLogoutButton(context),
                         SizedBox(height: 40),
                       ],
                     ),
                   ),
                 ),

                 
               // Back Button Layer (Topmost to receive touches)
               Positioned(
                 top: 0,
                 left: 0,
                 child: SafeArea(
                   child: Padding(
                     padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                     child: IconButton(
                       icon: Icon(Icons.arrow_back, color: Colors.white),
                       onPressed: () => Navigator.pop(context),
                       padding: EdgeInsets.zero,
                       constraints: BoxConstraints(),
                     ),
                   ),
                 ),
               ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return ModernCard(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      borderRadius: 24,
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

  Widget _buildPriceCard(BuildContext context, UserModel user) {
     return StreamBuilder<UserModel?>(
      stream: context.read<DatabaseService>().getUserStream(user.id),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? user;
        Map<String, double> prices = userData.itemPrices ?? {
          'Shirt': userData.pricePerWash ?? 0,
          'Pant': userData.pricePerWash ?? 0,
          'Eastern': userData.pricePerWash ?? 0,
        };

        return ModernCard(
          padding: EdgeInsets.all(24),
          borderRadius: 24,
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
                         decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                         child: Icon(Icons.attach_money, color: Colors.blue),
                       ),
                       SizedBox(width: 16),
                       Text('Service Rates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
                    ],
                  ),
                  TextButton(
                    onPressed: () => _showEditItemizedPriceDialog(context, user.id, prices),
                    child: Text('Edit', style: TextStyle(color: WashifyColors.primary)),
                  )
                ],
              ),
              Divider(height: 30),
              _buildPriceRow('Shirt', prices['Shirt'] ?? 0),
              SizedBox(height: 12),
              _buildPriceRow('Pant/Trouser', prices['Pant'] ?? 0),
              SizedBox(height: 12),
              _buildPriceRow('Eastern Wear', prices['Eastern'] ?? 0),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriceRow(String label, double price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
        Text('Rs. ${price.toStringAsFixed(0)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
      ],
    );
  }

  void _showEditItemizedPriceDialog(BuildContext context, String uid, Map<String, double> currentPrices) {
    TextEditingController shirtController = TextEditingController(text: (currentPrices['Shirt'] ?? 0).toStringAsFixed(0));
    TextEditingController pantController = TextEditingController(text: (currentPrices['Pant'] ?? 0).toStringAsFixed(0));
    TextEditingController easternController = TextEditingController(text: (currentPrices['Eastern'] ?? 0).toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Set Service Rates',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
                ),
                SizedBox(height: 8),
                Text(
                  'Set specific prices for different items.',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                _buildPriceInput('Shirt', shirtController),
                SizedBox(height: 16),
                _buildPriceInput('Pant/Trouser', pantController),
                SizedBox(height: 16),
                _buildPriceInput('Eastern Wear', easternController),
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
                            double shirt = double.tryParse(shirtController.text) ?? 0;
                            double pant = double.tryParse(pantController.text) ?? 0;
                            double eastern = double.tryParse(easternController.text) ?? 0;

                            Map<String, double> newPrices = {
                              'Shirt': shirt,
                              'Pant': pant,
                              'Eastern': eastern,
                            };

                            // Update item prices
                            await context.read<DatabaseService>().updateUserItemPrices(uid, newPrices);
                            
                            // Update base pricePerWash to the minimum price (for "Starting From...")
                            double minPrice = [shirt, pant, eastern].reduce((a, b) => a < b ? a : b);
                            await context.read<DatabaseService>().updateUserPrice(uid, minPrice);

                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('Save Prices', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: WashifyColors.textDark)),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50], 
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixText: 'Rs. ',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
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

        return ModernCard(
          padding: EdgeInsets.all(24),
          borderRadius: 24,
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
                    onPressed: () => _showDiscountDialog(context, userData.id, discount, minOrder, userData.discountExpiry),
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

  void _showDiscountDialog(BuildContext context, String uid, double currentDiscount, int currentMin, String? currentExpiry) {
    TextEditingController discountController = TextEditingController(text: currentDiscount > 0 ? currentDiscount.toStringAsFixed(0) : '');
    TextEditingController minOrderController = TextEditingController(text: currentMin > 0 ? currentMin.toString() : '');
    DateTime? _selectedDate = currentExpiry != null ? DateTime.tryParse(currentExpiry) : null;
    TimeOfDay? _selectedTime = _selectedDate != null ? TimeOfDay.fromDateTime(_selectedDate) : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            insetPadding: EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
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

                    SizedBox(height: 16),

                    Text('Offer Expires On', style: TextStyle(fontWeight: FontWeight.w600)),
                    SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                         DateTime now = DateTime.now();
                         DateTime initialDate = _selectedDate ?? now;
                         if (initialDate.isBefore(now)) {
                           initialDate = now;
                         }

                         final DateTime? pickedDate = await showDatePicker(
                           context: context,
                           initialDate: initialDate,
                           firstDate: now,
                           lastDate: now.add(Duration(days: 365)),
                           builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: WashifyColors.primary,
                                    onPrimary: Colors.white,
                                    onSurface: WashifyColors.textDark,
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(foregroundColor: WashifyColors.primary),
                                  ),
                                ),
                                child: child!,
                              );
                           },
                         );
                         if (pickedDate != null) {
                           final TimeOfDay? pickedTime = await showTimePicker(
                             context: context,
                             initialTime: _selectedTime ?? TimeOfDay.now(),
                             builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary: WashifyColors.primary,
                                      onPrimary: Colors.white,
                                      onSurface: WashifyColors.textDark,
                                    ),
                                    textButtonTheme: TextButtonThemeData(
                                      style: TextButton.styleFrom(foregroundColor: WashifyColors.primary),
                                    ),
                                  ),
                                  child: child!,
                                );
                             },
                           );
                           if (pickedTime != null) {
                             setState(() {
                               _selectedDate = pickedDate;
                               _selectedTime = pickedTime;
                             });
                           }
                         }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedDate != null 
                                ? "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')} ${_selectedTime!.format(context)}"
                                : 'Select Date & Time',
                              style: TextStyle(color: _selectedDate != null ? Colors.black : Colors.grey),
                            ),
                            Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                          ],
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
                                
                                String? expiryIso;
                                if (_selectedDate != null && _selectedTime != null) {
                                  final dt = DateTime(
                                    _selectedDate!.year, 
                                    _selectedDate!.month, 
                                    _selectedDate!.day, 
                                    _selectedTime!.hour, 
                                    _selectedTime!.minute
                                  );
                                  expiryIso = dt.toIso8601String();
                                }
                                
                                await context.read<DatabaseService>().updateUserDiscount(uid, percent, minOrder, expiryIso);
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
      ),
    );
  }

  Widget _buildDeliveryCard(BuildContext context, UserModel user) {
    return StreamBuilder<UserModel?>(
      stream: context.read<DatabaseService>().getUserStream(user.id),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? user;
        double delivery = userData.deliveryCharges ?? 0.0;

        return ModernCard(
          padding: EdgeInsets.all(24),
          borderRadius: 24,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                     Container(
                       padding: EdgeInsets.all(10),
                       decoration: BoxDecoration(color: Colors.purple.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                       child: Icon(Icons.local_shipping, color: Colors.purple),
                     ),
                     SizedBox(width: 16),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text('Delivery Charge', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark), overflow: TextOverflow.ellipsis),
                           Text(delivery > 0 ? 'Rs. ${delivery.toStringAsFixed(0)}' : 'Free', style: TextStyle(fontSize: 14, color: Colors.grey[600]), overflow: TextOverflow.ellipsis),
                         ],
                       ),
                     ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _showEditDeliveryDialog(context, userData.id, delivery),
                child: Text('Edit', style: TextStyle(color: WashifyColors.primary)),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildDeliveryTimeCard(BuildContext context, UserModel user) {
    return StreamBuilder<UserModel?>(
      stream: context.read<DatabaseService>().getUserStream(user.id),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? user;
        String time = userData.deliveryTime ?? 'Not Set';

        return ModernCard(
          padding: EdgeInsets.all(24),
          borderRadius: 24,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                     Container(
                       padding: EdgeInsets.all(10),
                       decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                       child: Icon(Icons.access_time_filled, color: Colors.teal),
                     ),
                     SizedBox(width: 16),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text('Standard Delivery', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark), overflow: TextOverflow.ellipsis),
                           Text(time, style: TextStyle(fontSize: 14, color: Colors.grey[600]), overflow: TextOverflow.ellipsis),
                         ],
                       ),
                     ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _showEditDeliveryTimeDialog(context, userData.id, time),
                child: Text('Edit', style: TextStyle(color: WashifyColors.primary)),
              )
            ],
          ),
        );
      },
    );
  }

  void _showEditDeliveryTimeDialog(BuildContext context, String uid, String currentTime) {
    String selectedTime = currentTime == 'Not Set' ? '2 Days' : currentTime;
    List<String> options = ['Same Day', '1 Day', '2 Days', '3 Days', '4-5 Days', '1 Week'];
    if (!options.contains(selectedTime)) selectedTime = options[2];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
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
                  Text(
                    'Delivery Time',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Select your standard turnaround time.',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedTime,
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        icon: Icon(Icons.keyboard_arrow_down_rounded, color: WashifyColors.primary),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: WashifyColors.textDark),
                        items: options.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedTime = newValue!;
                          });
                        },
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
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              await context.read<DatabaseService>().updateDeliveryTime(uid, selectedTime);
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  void _showEditDeliveryDialog(BuildContext context, String uid, double currentCharges) {
    TextEditingController controller = TextEditingController(text: currentCharges > 0 ? currentCharges.toStringAsFixed(0) : '');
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
                'Delivery Charges',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
              ),
              SizedBox(height: 8),
              Text(
                'Set your delivery fee for drop-off/pick-up services.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50], 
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
                    hintText: '0',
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
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          double? newCharges = double.tryParse(controller.text) ?? 0.0;
                          await context.read<DatabaseService>().updateDeliveryCharges(uid, newCharges);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
