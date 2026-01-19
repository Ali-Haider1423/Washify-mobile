import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../models/chat_model.dart';

class DatabaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final Uuid _uuid = Uuid();

  // --- Users ---
  Future<UserModel?> getUser(String uid) async {
    DataSnapshot snapshot = await _db.child('users/$uid').get();
    if (snapshot.exists) {
      return UserModel.fromMap(snapshot.value as Map);
    }
    return null;
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _db.child('users/$uid').onValue.map((event) {
      if (event.snapshot.exists) {
        return UserModel.fromMap(event.snapshot.value as Map);
      }
      return null;
    });
  }

  Future<List<UserModel>> getSellers() async {
    // Note: In a real app with many users, we should use a query. 
    // RTDB filtering can be complex, for prototype fetching all users and filtering is acceptable if dataset is small.
    // Or simpler: Maintain a separate 'sellers' node. 
    // Constructing query: 'orderByChild("role").equalTo("seller")' requires indexing.
    // We'll trust the user to add index rules or just fetch all for now suitable for prototype.
    
    DataSnapshot snapshot = await _db.child('users').get();
    List<UserModel> sellers = [];
    if (snapshot.exists) {
      Map<dynamic, dynamic> values = snapshot.value as Map;
      values.forEach((key, value) {
        UserModel user = UserModel.fromMap(value);
        if (user.role == 'seller') {
          sellers.add(user);
        }
      });
    }
    return sellers;
  }

  Future<void> updateUserPrice(String uid, double price) async {
    await _db.child('users/$uid').update({'pricePerWash': price});
  }

  Future<void> updateUserDiscount(String uid, double percent, int minOrder, String? expiry) async {
    await _db.child('users/$uid').update({
      'discountPercent': percent,
      'minOrderForDiscount': minOrder,
      'discountExpiry': expiry,
    });
  }

  Future<void> updateDeliveryCharges(String uid, double charges) async {
    await _db.child('users/$uid').update({'deliveryCharges': charges});
  }

  Future<void> updateDeliveryTime(String uid, String time) async {
    await _db.child('users/$uid').update({'deliveryTime': time});
  }

  Future<void> updateUserItemPrices(String uid, Map<String, double> prices) async {
    await _db.child('users/$uid').update({'itemPrices': prices});
  }

  Future<void> updateUserArea(String uid, String area) async {
    await _db.child('users/$uid').update({'area': area});
  }

  // --- Orders ---
  Future<OrderModel> placeOrder(OrderModel order) async {
    // Save order
    await _db.child('orders/${order.id}').set(order.toMap());
    
    // Auto initiate chat
    String chatId = 'chat_${_uuid.v4()}';
    ChatModel chat = ChatModel(
      id: chatId,
      orderId: order.id,
      participants: [order.studentId, order.sellerId],
      participantNames: {
         order.studentId: order.studentName,
         order.sellerId: order.sellerName
      },
      lastUpdated: DateTime.now().toIso8601String(),
    );
    await _db.child('chats/$chatId').set(chat.toMap());
    
    // Send welcome message
    String msgId = _uuid.v4();
    MessageModel welcomeMsg = MessageModel(
      id: msgId,
      senderId: order.sellerId,
      text: 'Hello ${order.studentName}! I received your order. I will process it soon.',
      timestamp: DateTime.now().toIso8601String(),
    );
    await _db.child('chats/$chatId/messages/$msgId').set(welcomeMsg.toMap());
    
    return order;
  }

  Stream<List<OrderModel>> getOrdersStream(String userId, String role) {
    return _db.child('orders').onValue.map((event) {
      List<OrderModel> orders = [];
      if (event.snapshot.exists) {
        Map<dynamic, dynamic> values = event.snapshot.value as Map;
        values.forEach((key, value) {
          OrderModel order = OrderModel.fromMap(value);
          if (role == 'student' && order.studentId == userId) {
            orders.add(order);
          } else if (role == 'seller' && order.sellerId == userId) {
            orders.add(order);
          }
        });
      }
      // Sort by date desc
      orders.sort((a, b) => b.date.compareTo(a.date));
      return orders;
    });
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    // 1. Update status
    await _db.child('orders/$orderId').update({'status': newStatus});

    // 2. Fetch order to get details for message
    DataSnapshot orderSnapshot = await _db.child('orders/$orderId').get();
    if (orderSnapshot.exists) {
      OrderModel order = OrderModel.fromMap(orderSnapshot.value as Map);
      
      // 3. Find Chat
      // We look for the chat associated with this orderId
      DataSnapshot chatsSnapshot = await _db.child('chats').get();
      if (chatsSnapshot.exists) {
        Map<dynamic, dynamic> values = chatsSnapshot.value as Map;
        String? targetChatId;
        
        values.forEach((key, value) {
          if (value['orderId'] == orderId) {
            targetChatId = value['id'];
          }
        });

        if (targetChatId != null) {
          // 4. Send Automated Message
          String messageText = "Hey ${order.studentName} your order is now in $newStatus";
          await sendMessage(targetChatId!, order.sellerId, messageText);
        }
      }
    }
  }

  Future<void> confirmOrderReceipt(String orderId) async {
    await _db.child('orders/$orderId').update({'isStudentConfirmed': true});
  }

  Stream<OrderModel?> getOrderStream(String orderId) {
    return _db.child('orders/$orderId').onValue.map((event) {
      if (event.snapshot.exists) {
        return OrderModel.fromMap(event.snapshot.value as Map);
      }
      return null;
    });
  }

  Future<void> submitOrderRating(String orderId, String sellerId, double rating, String review) async {
    // 1. Update Order
    await _db.child('orders/$orderId').update({
      'rating': rating,
      'review': review,
    });

    // 2. Recalculate Seller Average
    // Fetch all orders for this seller (inefficient for large scale, but fine for prototype)
    // Better approach: Maintain 'totalRating' and 'ratingCount' on User model and increment atomically.
    // For now, we will fetch orders to be safe.
    
    DataSnapshot snapshot = await _db.child('orders').get();
    if (snapshot.exists) {
       Map<dynamic, dynamic> values = snapshot.value as Map;
       double totalRating = 0;
       int count = 0;
       
       values.forEach((key, value) {
         OrderModel o = OrderModel.fromMap(value);
         if (o.sellerId == sellerId && o.rating != null) {
           totalRating += o.rating!;
           count++;
         }
       });

       double newAverage = count > 0 ? totalRating / count : 0;
       
       // Update Seller Profile
       await _db.child('users/$sellerId').update({
         'rating': newAverage,
         'reviews': count,
       });
    }
  }

  Future<List<OrderModel>> getSellerReviews(String sellerId) async {
    DataSnapshot snapshot = await _db.child('orders').get();
    List<OrderModel> reviews = [];
    if (snapshot.exists) {
      Map<dynamic, dynamic> values = snapshot.value as Map;
      values.forEach((key, value) {
        OrderModel order = OrderModel.fromMap(value);
        if (order.sellerId == sellerId && order.review != null && order.review!.isNotEmpty) {
          reviews.add(order);
        }
      });
    }
    // Sort by date desc
    reviews.sort((a, b) => b.date.compareTo(a.date));
    return reviews;
  }

  // --- Chats ---
  Stream<List<ChatModel>> getChatsStream(String userId) {
    return _db.child('chats').onValue.map((event) {
      List<ChatModel> chats = [];
      if (event.snapshot.exists) {
        Map<dynamic, dynamic> values = event.snapshot.value as Map;
        values.forEach((key, value) {
          try {
            ChatModel chat = ChatModel.fromMap(value);
            if (chat.participants.contains(userId)) {
              chats.add(chat);
            }
          } catch (e) {
            print("Error parsing chat: $e");
          }
        });
      }
      chats.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
      return chats;
    });
  }

  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return _db.child('chats/$chatId/messages').onValue.map((event) {
      List<MessageModel> messages = [];
      if (event.snapshot.exists) {
        Map<dynamic, dynamic> values = event.snapshot.value as Map;
         values.forEach((key, value) {
           messages.add(MessageModel.fromMap(value));
         });
      }
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    });
  }

  Future<void> sendMessage(String chatId, String senderId, String text) async {
    String msgId = _uuid.v4();
    String timestamp = DateTime.now().toIso8601String();
    
    MessageModel msg = MessageModel(
      id: msgId,
      senderId: senderId,
      text: text,
      timestamp: timestamp,
    );
    
    // Get current chat to update unread counts
    DataSnapshot chatSnapshot = await _db.child('chats/$chatId').get();
    Map<String, int> unreadCounts = {};
    if (chatSnapshot.exists) {
      ChatModel chat = ChatModel.fromMap(chatSnapshot.value as Map);
      unreadCounts = Map<String, int>.from(chat.unreadCounts);
    }

    // Increment for all OTHER participants
    DataSnapshot participantsSnapshot = await _db.child('chats/$chatId/participants').get();
    if (participantsSnapshot.exists) {
       List<dynamic> parts = participantsSnapshot.value as List;
       for (var uid in parts) {
         if (uid != senderId) {
           unreadCounts[uid.toString()] = (unreadCounts[uid.toString()] ?? 0) + 1;
         }
       }
    }

    await _db.child('chats/$chatId/messages/$msgId').set(msg.toMap());
    await _db.child('chats/$chatId').update({
      'lastUpdated': timestamp,
      'unreadCounts': unreadCounts
    });
  }

  Future<void> markChatAsRead(String chatId, String userId) async {
    DataSnapshot snapshot = await _db.child('chats/$chatId/unreadCounts').get();
    if (snapshot.exists) {
       Map<dynamic, dynamic> counts = snapshot.value as Map;
       counts[userId] = 0; // Reset to 0
       await _db.child('chats/$chatId/unreadCounts').update(counts.cast<String, Object>());
    }
  }

  Stream<int> getUnreadChatsCountStream(String userId) {
    return _db.child('chats').onValue.map((event) {
      int totalUnread = 0;
      if (event.snapshot.exists) {
        Map<dynamic, dynamic> values = event.snapshot.value as Map;
        values.forEach((key, value) {
          try {
            ChatModel chat = ChatModel.fromMap(value);
            if (chat.participants.contains(userId)) {
              totalUnread += (chat.unreadCounts[userId] ?? 0);
            }
          } catch (e) {
            // ignore
          }
        });
      }
      return totalUnread;
    });
  }
}
