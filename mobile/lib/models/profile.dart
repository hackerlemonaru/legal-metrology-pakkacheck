/// Application Roles (3-tier strict RBAC)
enum UserRole {
  controller,
  assistantController,
  inspector;

  static UserRole fromString(String value) {
    switch (value.toUpperCase()) {
      case 'CONTROLLER':
        return UserRole.controller;
      case 'ASSISTANT_CONTROLLER':
        return UserRole.assistantController;
      case 'INSPECTOR':
      default:
        return UserRole.inspector;
    }
  }

  String toDbString() {
    switch (this) {
      case UserRole.controller:
        return 'CONTROLLER';
      case UserRole.assistantController:
        return 'ASSISTANT_CONTROLLER';
      case UserRole.inspector:
        return 'INSPECTOR';
    }
  }

  String get displayTitle {
    switch (this) {
      case UserRole.controller:
        return 'Controller of Legal Metrology';
      case UserRole.assistantController:
        return 'Assistant Controller of Legal Metrology';
      case UserRole.inspector:
        return 'Inspector of Legal Metrology';
    }
  }
}

/// User Profile Entity
class UserProfile {
  final String id;
  final String fullName;
  final String officialEmail;
  final String mobile;
  final String employeeId;
  final String state;
  final String district;
  final UserRole role;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.officialEmail,
    required this.mobile,
    required this.employeeId,
    required this.state,
    required this.district,
    required this.role,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'Officer',
      officialEmail: json['official_email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      state: json['state'] as String? ?? '',
      district: json['district'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String? ?? 'INSPECTOR'),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'official_email': officialEmail,
      'mobile': mobile,
      'employee_id': employeeId,
      'state': state,
      'district': district,
      'role': role.toDbString(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Convenience fallback for demo/offline mock inspector
  factory UserProfile.demoInspector() {
    return UserProfile(
      id: 'demo-inspector-001',
      fullName: 'Inspector R. K. Sharma',
      officialEmail: 'inspector.sharma@gov.in',
      mobile: '+91 98765 43210',
      employeeId: 'DL-LM-2026-440',
      state: 'Delhi',
      district: 'New Delhi',
      role: UserRole.inspector,
      createdAt: DateTime.now(),
    );
  }
}
