import 'package:flutter/foundation.dart';

@immutable
class ApiUser {
  final int id;
  final String email;
  final bool isStaff;
  final bool isActive;
  final bool isSuperuser;
  final String? lastLogin;   // keep as string unless you need DateTime
  final String dateJoined;

  const ApiUser({
    required this.id,
    required this.email,
    required this.isStaff,
    required this.isActive,
    required this.isSuperuser,
    this.lastLogin,
    required this.dateJoined,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) => ApiUser(
        id: json['id'] as int,
        email: json['email'] as String,
        isStaff: json['is_staff'] as bool,
        isActive: json['is_active'] as bool,
        isSuperuser: json['is_superuser'] as bool,
        lastLogin: json['last_login'] as String?,
        dateJoined: json['date_joined'] as String,
      );
    Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'is_staff': isStaff,
    'is_active': isActive,
    'is_superuser': isSuperuser,
    'last_login': lastLogin,
    'date_joined': dateJoined,
  };
}
