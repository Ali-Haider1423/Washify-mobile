import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../student/student_home.dart';
import '../seller/seller_dashboard.dart';
import '../../theme.dart';
import '../../widgets/modern_card.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _areaController = TextEditingController();
  
  String _role = 'student'; // Default
  bool _isLoading = false;

  void _register() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty || _nameController.text.isEmpty) return;
    
    setState(() => _isLoading = true);
    try {
      await context.read<AuthService>().signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        name: _nameController.text.trim(),
        role: _role,
        area: _role == 'seller' ? _areaController.text.trim() : null,
      );
      
      // Navigate based on role
       if (!mounted) return;
       if (_role == 'seller') {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => SellerDashboardScreen()), (route) => false);
       } else {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => StudentHomeScreen()), (route) => false);
       }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
       setState(() => _isLoading = false);
    } 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
               Align(
                alignment: Alignment.centerLeft,
                child: IconButton(icon: Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context), padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
              ),
              SizedBox(height: 20),
              Center(
                child: Hero(
                  tag: 'logo',
                  child: Container(
                    width: 80,
                    height: 80,
                    margin: EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      image: DecorationImage(image: AssetImage('assets/images/logo.jpg'), fit: BoxFit.contain),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                         BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 20, offset: Offset(0,10))
                      ]
                    ),
                  ),
                ),
              ),
              ModernCard(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Create Account', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
                    SizedBox(height: 32),
                    
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name', 
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.grey[50]
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email', 
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.grey[50]
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password', 
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.grey[50]
                      ),
                      obscureText: true,
                    ),
                    SizedBox(height: 24),
                    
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
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            filled: true,
                            fillColor: Colors.grey[50]
                          ),
                        ),
                      ),
                    SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Color(0xFF00B4DB),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 5,
                          shadowColor: Color(0xFF00B4DB).withOpacity(0.4),
                        ),
                        child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Register', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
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
