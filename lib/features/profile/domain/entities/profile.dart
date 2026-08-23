class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String employeeId;
  final String region;
  final String wilaya;
  final DateTime employeeSince;
  final String? avatarUrl;
  final bool isOnline;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.employeeId,
    required this.region,
    required this.wilaya,
    required this.employeeSince,
    this.avatarUrl,
    this.isOnline = true,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawRole = json['role']?.toString() ?? 'delegate';
    final formattedRole = rawRole == 'delegate' ? 'Délégué Commercial' : rawRole;

    return UserProfile(
      id: json['id']?.toString() ?? '1',
      name: json['name']?.toString() ?? 'Délégué Commercial',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: formattedRole,
      employeeId: json['delegateCode']?.toString() ?? json['employee_id']?.toString() ?? 'DEL-2026-000001',
      region: json['region']?.toString() ?? 'Algiers',
      wilaya: json['wilaya']?.toString() ?? '16 - Alger',
      employeeSince: DateTime.now().subtract(const Duration(days: 90)),
      avatarUrl: json['avatarUrl']?.toString(),
      isOnline: json['status'] == 'online' || json['is_active'] == true,
    );
  }

  String get initials {
    final trimmed = name.trim();
    final words = trimmed.split(' ');
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return trimmed.isNotEmpty ? trimmed.substring(0, trimmed.length.clamp(0, 2)).toUpperCase() : 'DEL';
  }
}

class PerformanceData {
  final double performancePercent;
  final String performanceLabel;
  final double monthlyTarget;
  final double monthlyAchieved;
  final int todayOrders;
  final double commissions;

  const PerformanceData({
    required this.performancePercent,
    required this.performanceLabel,
    required this.monthlyTarget,
    required this.monthlyAchieved,
    required this.todayOrders,
    required this.commissions,
  });
}

class ProfileStatistics {
  final int totalOrders;
  final double totalRevenue;
  final int activeClients;
  final double successRate;

  const ProfileStatistics({
    required this.totalOrders,
    required this.totalRevenue,
    required this.activeClients,
    required this.successRate,
  });
}

class SystemStatus {
  final bool apiOnline;
  final bool socketOnline;
  final bool databaseOnline;
  final Duration lastSync;
  final String appVersion;

  const SystemStatus({
    required this.apiOnline,
    required this.socketOnline,
    required this.databaseOnline,
    required this.lastSync,
    required this.appVersion,
  });
}

class AppSettings {
  final String language;
  final bool darkMode;
  final bool notificationsEnabled;
  final bool biometricEnabled;

  const AppSettings({
    required this.language,
    required this.darkMode,
    required this.notificationsEnabled,
    required this.biometricEnabled,
  });

  AppSettings copyWith({
    String? language,
    bool? darkMode,
    bool? notificationsEnabled,
    bool? biometricEnabled,
  }) {
    return AppSettings(
      language: language ?? this.language,
      darkMode: darkMode ?? this.darkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}
