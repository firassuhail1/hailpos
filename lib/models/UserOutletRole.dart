import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Role.dart';
import 'package:pos/models/User.dart';

class UserOutletRole {
  final int id;
  final User user;
  final Outlet outlet;
  final Role role;
  DateTime createdAt;

  UserOutletRole({
    required this.id,
    required this.user,
    required this.outlet,
    required this.role,
    required this.createdAt,
  });

  factory UserOutletRole.fromJson(Map<String, dynamic> json) {
    print('parsing user outlet role...');
    return UserOutletRole(
      id: json['id'],
      user: User.fromJson(json['user']),
      outlet: Outlet.fromJson(json['outlet']),
      role: Role.fromJson(json['role']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': user.id,
      'outlet_id': outlet.id,
      'role_id': role.id,
      'user': user.toJson(),
      'outlet': outlet.toJson(),
      'role': role.toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
