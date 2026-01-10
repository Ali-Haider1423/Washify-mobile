class ChatModel {
  final String id;
  final String orderId;
  final List<String> participants;
  final Map<String, String> participantNames;
  final String lastUpdated;

  ChatModel({
    required this.id,
    required this.orderId,
    required this.participants,
    required this.participantNames,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'participants': participants,
      'participantNames': participantNames,
      'lastUpdated': lastUpdated,
    };
  }

  factory ChatModel.fromMap(Map<dynamic, dynamic> map) {
    return ChatModel(
      id: map['id'] ?? '',
      orderId: map['orderId'] ?? '',
      participants: List<String>.from(map['participants']),
      participantNames: Map<String, String>.from(map['participantNames']),
      lastUpdated: map['lastUpdated'] ?? '',
    );
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final String timestamp;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'text': text,
      'timestamp': timestamp,
    };
  }

  factory MessageModel.fromMap(Map<dynamic, dynamic> map) {
    return MessageModel(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      text: map['text'] ?? '',
      timestamp: map['timestamp'] ?? '',
    );
  }
}
