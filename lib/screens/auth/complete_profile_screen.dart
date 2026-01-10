import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../student/student_home.dart';
import '../seller/seller_dashboard.dart';
import '../../theme.dart';

class CompleteProfileScreen extends StatefulWidget {
  final User user;

  const CompleteProfileScreen({required this.user});

  @override
  _CompleteProfileScreenState createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  String _role = 'student';
  final _areaController = TextEditingController();
  bool _isLoading = false;

  void _completeProfile() async {
    if (_role == 'seller' && _areaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please enter your service area')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dbRef = FirebaseDatabase.instance.ref();
      
      UserModel newUser = UserModel(
        id: widget.user.uid,
        email: widget.user.email ?? '',
        name: widget.user.displayName ?? 'User',
        role: _role,
        area: _role == 'seller' ? _areaController.text.trim() : null,
        rating: _role == 'seller' ? 5.0 : null,
        reviews: _role == 'seller' ? 0 : null,
        pricePerWash: _role == 'seller' ? 10.0 : null,
      );

      await dbRef.child('users/${widget.user.uid}').set(newUser.toMap());

      if (!mounted) return;
      
      if (_role == 'seller') {
         Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => SellerDashboardScreen()), (route) => false);
      } else {
         Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => StudentHomeScreen()), (route) => false);
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 40),
              Text(
                'Almost There!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
              ),
              SizedBox(height: 16),
              Text(
                'Please select your role to continue as ${widget.user.displayName}',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              SizedBox(height: 48),
              
              Text('I am a:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildRoleSelector('Student', 'student', Icons.school),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildRoleSelector('Seller', 'seller', Icons.store),
                  ),
                ],
              ),

              if (_role == 'seller')
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: TextField(
                    controller: _areaController,
                    decoration: InputDecoration(
                      labelText: 'Service Area (e.g. University Rd)', 
                      prefixIcon: Icon(Icons.map_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                
              Spacer(),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _completeProfile,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Color(0xFF00B4DB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 5,
                  ),
                  child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Complete Setup', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector(String label, String value, IconData icon) {
    bool isSelected = _role == value;
    return InkWell(
      onTap: () => setState(() => _role = value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF00B4DB).withOpacity(0.1) : Colors.grey[50],
          border: Border.all(color: isSelected ? Color(0xFF00B4DB) : Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? Color(0xFF00B4DB) : Colors.grey),
            SizedBox(height: 8),
            Text(label, style: TextStyle(color: isSelected ? Color(0xFF00B4DB) : Colors.grey, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
