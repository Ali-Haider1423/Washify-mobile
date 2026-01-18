class UserModel {
  final String id;
  final String email;
  final String name;
  final String role; // 'student' or 'seller'
  final String? area;
  final double? rating;
  final int? reviews;
  final double? pricePerWash;
  final double? discountPercent;
  final int? minOrderForDiscount;
  final String? discountExpiry; // ISO8601 String
  final double? deliveryCharges; // New: Delivery Cost
  final String? deliveryTime; // New: Standard Delivery Time (e.g. "2 Days")

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.area,
    this.rating,
    this.reviews,
    this.pricePerWash,
    this.discountPercent,
    this.minOrderForDiscount,
    this.discountExpiry,
    this.deliveryCharges,
    this.deliveryTime,
  });

  factory UserModel.fromMap(Map<dynamic, dynamic> data) {
    return UserModel(
      id: data['id'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] ?? 'student',
      area: data['area'],
      rating: data['rating'] != null ? (data['rating'] as num).toDouble() : null,
      reviews: data['reviews'] != null ? (data['reviews'] as num).toInt() : null,
      pricePerWash: data['pricePerWash'] != null ? (data['pricePerWash'] as num).toDouble() : null,
      discountPercent: data['discountPercent'] != null ? (data['discountPercent'] as num).toDouble() : null,
      minOrderForDiscount: data['minOrderForDiscount'] != null ? (data['minOrderForDiscount'] as num).toInt() : null,
      discountExpiry: data['discountExpiry'],
      deliveryCharges: data['deliveryCharges'] != null ? (data['deliveryCharges'] as num).toDouble() : null,
      deliveryTime: data['deliveryTime'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'area': area,
      'rating': rating,
      'reviews': reviews,
      'pricePerWash': pricePerWash,
      'discountPercent': discountPercent,
      'minOrderForDiscount': minOrderForDiscount,
      'discountExpiry': discountExpiry,
      'deliveryCharges': deliveryCharges,
      'deliveryTime': deliveryTime,
    };
  }
}
