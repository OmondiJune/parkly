// lib/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String carPlate;
  final String? avatarUrl;
  final DateTime createdAt;
  final bool isAdmin;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.carPlate,
    this.avatarUrl,
    required this.createdAt,
    this.isAdmin = false,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      carPlate: data['car_plate'] ?? '',
      avatarUrl: data['avatar_url'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isAdmin: data['is_admin'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'email': email,
        'phone': phone,
        'car_plate': carPlate,
        'avatar_url': avatarUrl,
        'created_at': Timestamp.fromDate(createdAt),
        'is_admin': isAdmin,
      };

  UserModel copyWith({
    String? name,
    String? phone,
    String? carPlate,
    String? avatarUrl,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      carPlate: carPlate ?? this.carPlate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt,
      isAdmin: isAdmin,
    );
  }
}
