import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import 'register_screen.dart';
import '../student/student_home.dart';
import '../seller/seller_dashboard.dart';
import '../../theme.dart';
import '../../services/database_service.dart';
import 'complete_profile_screen.dart';
import '../../widgets/modern_card.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) return;
    
    setState(() => _isLoading = true);
    try {
      final authService = context.read<AuthService>();
      await authService.signIn(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (!mounted) return;

      // Fetch user role after login
      final userModel = await authService.getCurrentUser();
      
      if (!mounted) return;

      if (userModel != null) {
        if (userModel.role == 'seller') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SellerDashboardScreen()));
        } else {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => StudentHomeScreen()));
        }
      } else {
          // Normal login shouldn't reach here if auth succeeded but no profile (unless data corrupted)
          // But for Google Sign in it will!
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User profile not found.')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() => _isLoading = false);
    } 
  }

  void _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final authService = context.read<AuthService>();
      final userCredential = await authService.signInWithGoogle();
      
      if (userCredential != null && userCredential.user != null) {
        print("Google Sign-In Successful: ${userCredential.user!.email}");
        final user = userCredential.user!;
        
        // Check if profile exists
        if (!mounted) return;
        final userModel = await authService.getCurrentUser();
    
        if (!mounted) return;

        if (userModel != null) {
           // Existing user
           if (userModel.role == 'seller') {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SellerDashboardScreen()));
           } else {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => StudentHomeScreen()));
           }
        } else {
           // New user -> Complete Profile
           Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CompleteProfileScreen(user: user)));
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Google Sign In Failed: $e')));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                         Center(
                          child: Container(
                            width: 100,
                            height: 100,
                            margin: EdgeInsets.only(bottom: 32),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                 image: AssetImage('assets/images/logo.jpg'),
                                 fit: BoxFit.contain,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: Offset(0,10))
                              ]
                            ),
                          ),
                        ),
                        ModernCard(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Welcome Back!',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Sign in to continue',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey, fontSize: 14),
                              ),
                              SizedBox(height: 32),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))
                                  ]
                                ),
                                child: TextField(
                                  controller: _emailController,
                                  decoration: InputDecoration(
                                    labelText: 'Email', 
                                    prefixIcon: Icon(Icons.email_outlined),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                    filled: true,
                                    fillColor: Colors.white
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                ),
                              ),
                              SizedBox(height: 16),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))
                                  ]
                                ),
                                child: TextField(
                                  controller: _passwordController,
                                  decoration: InputDecoration(
                                    labelText: 'Password', 
                                    prefixIcon: Icon(Icons.lock_outline),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                    filled: true,
                                    fillColor: Colors.white
                                  ),
                                  obscureText: true,
                                ),
                              ),
                              SizedBox(height: 32),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    backgroundColor: Color(0xFF00B4DB),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    elevation: 5,
                                    shadowColor: Color(0xFF00B4DB).withOpacity(0.4),
                                  ),
                                  child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Login', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              SizedBox(height: 24),
                              Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("OR")), Expanded(child: Divider())]),
                              SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _isLoading ? null : _handleGoogleSignIn,
                                  icon: Icon(Icons.g_mobiledata, color: Colors.blue, size: 30), 
                                  label: Text('Sign in with Google', style: TextStyle(color: Colors.black)),
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Don't have an account?"),
                            TextButton(
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen())),
                              child: Text('Create Account'),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
