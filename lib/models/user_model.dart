import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String? profileImage;
  final DateTime createdAt;
  final bool isActive;
  final String role; // 'user' or 'admin'

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.profileImage,
    required this.createdAt,
    this.isActive = true,
    this.role = 'user',
  });

  bool get isAdmin => role == 'admin';

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l'.isEmpty ? phoneNumber.substring(phoneNumber.length - 2) : '$f$l';
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      profileImage: data['profileImage'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
      role: data['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        'profileImage': profileImage,
        'createdAt': Timestamp.fromDate(createdAt),
        'isActive': isActive,
        'role': role,
      };

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? profileImage,
    bool? isActive,
    String? role,
  }) =>
      UserModel(
        id: id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        phoneNumber: phoneNumber,
        profileImage: profileImage ?? this.profileImage,
        createdAt: createdAt,
        isActive: isActive ?? this.isActive,
        role: role ?? this.role,
      );
}
