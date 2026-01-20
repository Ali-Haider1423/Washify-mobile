import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/chat_model.dart';
import '../../models/user_model.dart';
import '../../models/order_model.dart';
import '../../services/database_service.dart';
import 'chat_screen.dart';
import '../../widgets/gradient_header.dart';
import '../../widgets/fade_in_slide.dart';
import '../../widgets/modern_card.dart';
import '../../theme.dart';
import '../student/student_profile.dart';
import '../seller/seller_profile.dart';

class ChatListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    if (user == null) return Center(child: Text('Login to chat'));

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
                  title: 'Your Chats',
                  subtitle: 'Messages',
                  location: userModel?.area ?? 'Set Location',
                  height: 190,
                  bottomPadding: 50,
                );
              }
            ),
          ),
          StreamBuilder<List<ChatModel>>(
            stream: context.read<DatabaseService>().getChatsStream(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
              
              final chats = snapshot.data ?? [];
              if (chats.isEmpty) {
                 return Positioned.fill(
                   top: 150,
                   child: Center(child: Text('No active chats')),
                 );
              }

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(20, 125, 20, 100), // 35% Overlap + Bottom Navbar Space
                itemCount: chats.length,
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  String otherId = chat.participants.firstWhere((p) => p != user.uid, orElse: () => '');
                  String otherName = chat.participantNames[otherId] ?? 'Unknown';

                  return StreamBuilder<OrderModel?>(
                    stream: context.read<DatabaseService>().getOrderStream(chat.orderId),
                    builder: (context, orderSnapshot) {
                      final order = orderSnapshot.data;
                      String status = order?.status ?? '...';
                      
                      return FadeInSlide(
                        delay: index * 0.1,
                        child: ModernCard(
                          margin: EdgeInsets.only(bottom: 12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                  chat: chat,
                                  currentUserId: user.uid,
                                  otherUserName: otherName,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: Colors.grey[100],
                                  child: Icon(Icons.person, color: Colors.grey[400]),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              otherName, 
                                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            chat.lastUpdated.length > 16 ? chat.lastUpdated.substring(11, 16) : '', 
                                            style: TextStyle(color: Colors.grey, fontSize: 12)
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100], 
                                              borderRadius: BorderRadius.circular(4)
                                            ),
                                            child: Text(
                                              chat.orderId.split('-').last, 
                                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[700])
                                            ),
                                          ),
                                          Container(
                                            height: 8, width: 8,
                                            decoration: BoxDecoration(
                                              color: (chat.unreadCounts[user.uid] ?? 0) > 0 ? Colors.red : Colors.transparent,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          // Status Badge
                                          Flexible(
                                            child: Container(
                                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: (status == 'Completed' && !order!.isStudentConfirmed)
                                                    ? Colors.purple[50]
                                                    : (status == 'Completed') ? Colors.green[50] : 
                                                       (status == 'In Progress') ? Colors.blue[50] : 
                                                       (status == 'Pending') ? Colors.orange[50] : Colors.grey[50],
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(
                                                  color: (status == 'Completed' && !order!.isStudentConfirmed)
                                                      ? Colors.purple
                                                      : (status == 'Completed') ? Colors.green : 
                                                         (status == 'In Progress') ? Colors.blue : 
                                                         (status == 'Pending') ? Colors.orange : Colors.grey,
                                                  width: 0.5
                                                )
                                              ),
                                              child: Text(
                                                (status == 'Completed' && !order!.isStudentConfirmed)
                                                    ? 'Confirmation Pending'
                                                    : status,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 10, 
                                                  fontWeight: FontWeight.bold,
                                                  color: (status == 'Completed' && !order!.isStudentConfirmed)
                                                      ? Colors.purple
                                                      : (status == 'Completed') ? Colors.green : 
                                                         (status == 'In Progress') ? Colors.blue : 
                                                         (status == 'Pending') ? Colors.orange : Colors.grey[700]
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Tap to view messages', 
                                        maxLines: 1, 
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: Colors.grey[500], fontSize: 13)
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
                  );
                },
              );
            },
          ),
          Positioned(
            top: 50,
            right: 20,
            child: GestureDetector(
               onTap: () async {
                 final db = context.read<DatabaseService>();
                 final userModel = await db.getUser(user.uid);
                 if (userModel != null && userModel.role == 'seller') {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => SellerProfileScreen()));
                 } else {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => StudentProfileScreen()));
                 }
               },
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
          )
        ],
      ),
    );
  }
}
