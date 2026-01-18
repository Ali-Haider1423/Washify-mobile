import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../theme.dart';
import '../../widgets/gradient_header.dart';
import '../auth/login_screen.dart';
import '../../widgets/modern_card.dart';

class StudentProfileScreen extends StatefulWidget {
  @override
  _StudentProfileScreenState createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WashifyColors.background,
      body: FutureBuilder<UserModel?>(
        future: context.read<AuthService>().getCurrentUser().then((u) => 
          u != null ? context.read<DatabaseService>().getUser(u.id) : null),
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
                     padding: EdgeInsets.fromLTRB(24, 140, 24, 24),
                     child: Column(
                       children: [
                         _buildProfileHeader(user),
                         SizedBox(height: 24),
                         _buildLocationCard(context, user),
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
             backgroundColor: Color(0xFF00B4DB).withOpacity(0.1),
             child: Text(user.name[0].toUpperCase(), style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF00B4DB))),
           ),
           SizedBox(height: 16),
           Text(user.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
           SizedBox(height: 4),
           Text(user.email, style: TextStyle(color: Colors.grey)),
           SizedBox(height: 8),
           Container(
             padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
             decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
             child: Text('Student Account', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
           )
        ],
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, UserModel user) {
    return StreamBuilder<UserModel?>(
      stream: context.read<DatabaseService>().getUserStream(user.id),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? user;
        String location = userData.area ?? 'Not set';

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
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.location_on, color: Colors.red),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WashifyColors.textDark)),
                          Text(location, style: TextStyle(fontSize: 14, color: Colors.grey[600]), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton( // Changed to icon button for space
                onPressed: () => _showLocationDialog(context, userData.id, userData.area),
                icon: Icon(Icons.edit, color: WashifyColors.primary),
              )
            ],
          ),
        );
      }
    );
  }

  void _showLocationDialog(BuildContext context, String uid, String? currentArea) {
    TextEditingController controller = TextEditingController(text: currentArea);
    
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
                'Set Location',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
              ),
              SizedBox(height: 8),
              Text(
                'Enter your delivery address or area.',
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
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: WashifyColors.textDark),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                    hintText: 'e.g. University Road, NY',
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
                        boxShadow: [BoxShadow(color: WashifyColors.primary.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 5))],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                           if (controller.text.isNotEmpty) {
                             await context.read<DatabaseService>().updateUserArea(uid, controller.text);
                             Navigator.pop(context);
                           }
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
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => LoginScreen()),
            (Route<dynamic> route) => false,
          );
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
