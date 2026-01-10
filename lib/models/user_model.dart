class UserModel {
  final String id;
  final String email;
  final String name;
  final String role; // 'student' or 'seller'
  final String? area;
  final double? rating;
  final int? reviews;
  final double? pricePerWash;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.area,
    this.rating,
    this.reviews,
    this.pricePerWash,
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
    };
  }
}
