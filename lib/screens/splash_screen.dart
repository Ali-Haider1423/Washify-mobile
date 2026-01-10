import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import 'auth/login_screen.dart';
import 'student/student_home.dart';
import 'seller/seller_dashboard.dart';
import '../../theme.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Artificial delay for splash effect
    await Future.delayed(Duration(seconds: 2));

    if (!mounted) return;


    final authService = context.read<AuthService>();
    try {
      final userModel = await authService.getCurrentUser();
      
      if (!mounted) return;

      if (userModel != null) {
        if (userModel.role == 'seller') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SellerDashboardScreen()));
        } else {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => StudentHomeScreen()));
        }
      } else {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
      }
    } catch (e) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Or WashifyColors.darkBlue for contrast
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/logo.jpg'),
                  fit: BoxFit.contain,
                ),
                borderRadius: BorderRadius.circular(30), // Optional: rounds the logo icon itself
              ),
            ),
            SizedBox(height: 24),
            // Optional: Loading indicator below logo
            CircularProgressIndicator(color: WashifyColors.cyan),
          ],
        ),
      ),
    );
  }
}
