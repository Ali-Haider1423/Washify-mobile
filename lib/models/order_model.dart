class OrderModel {
  final String id;
  final String studentId;
  final String studentName;
  final String sellerId;
  final String sellerName;
  final String status; // Pending, In Progress, Completed
  final List<OrderItem> items;
  final double amount;
  final String date;
  final double? rating;
  final String? review;
  final bool isStudentConfirmed; // New field
  final double? originalAmount; // New field for pre-discount price
  final bool isDelivery; // New: Delivery vs Pickup
  final double deliveryCharge; // New: Charge amount

  OrderModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.sellerId,
    required this.sellerName,
    required this.status,
    required this.items,
    required this.amount,
    required this.date,
    this.rating,
    this.review,
    this.isStudentConfirmed = false,
    this.originalAmount,
    this.isDelivery = false,
    this.deliveryCharge = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'status': status,
      'items': items.map((x) => x.toMap()).toList(),
      'amount': amount,
      'date': date,
      'rating': rating,
      'review': review,
      'isStudentConfirmed': isStudentConfirmed,
      'originalAmount': originalAmount,
      'isDelivery': isDelivery,
      'deliveryCharge': deliveryCharge,
    };
  }

  factory OrderModel.fromMap(Map<dynamic, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'] ?? '',
      status: map['status'] ?? 'Pending',
      items: List<OrderItem>.from(
          (map['items'] as List<dynamic>).map((x) => OrderItem.fromMap(x))),
      amount: (map['amount'] as num).toDouble(),
      date: map['date'] ?? '',
      rating: map['rating'] != null ? (map['rating'] as num).toDouble() : null,
      review: map['review'],
      isStudentConfirmed: map['isStudentConfirmed'] ?? false,
      originalAmount: map['originalAmount'] != null ? (map['originalAmount'] as num).toDouble() : null,
      isDelivery: map['isDelivery'] ?? false,
      deliveryCharge: map['deliveryCharge'] != null ? (map['deliveryCharge'] as num).toDouble() : 0.0,
    );
  }
}

class OrderItem {
  final String name;
  final int quantity;

  OrderItem({required this.name, required this.quantity});

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromMap(Map<dynamic, dynamic> map) {
    return OrderItem(
      name: map['name'] ?? '',
      quantity: (map['quantity'] as num).toInt(),
    );
  }
}
