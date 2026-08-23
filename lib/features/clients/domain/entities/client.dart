enum ClientStatus { active, inactive, suspended }

enum BusinessType { retail, wholesaler, distributor }

class Client {
  final String id;
  final String code;
  final String name;
  final String region;
  final String wilaya;
  final String address;
  final String phone;
  final String? whatsapp;
  final double latitude;
  final double longitude;
  final ClientStatus status;
  final BusinessType businessType;
  final double creditLimit;
  final double outstandingBalance;
  final int totalOrders;
  final double totalRevenue;
  final DateTime? lastOrderDate;
  final DateTime customerSince;
  final bool isFavorite;
  final String? logoUrl;
  final String? delegateId;

  const Client({
    required this.id,
    required this.code,
    required this.name,
    required this.region,
    required this.wilaya,
    required this.address,
    required this.phone,
    this.whatsapp,
    this.latitude = 0,
    this.longitude = 0,
    this.status = ClientStatus.active,
    this.businessType = BusinessType.retail,
    this.creditLimit = 0,
    this.outstandingBalance = 0,
    this.totalOrders = 0,
    this.totalRevenue = 0,
    this.lastOrderDate,
    required this.customerSince,
    this.isFavorite = false,
    this.logoUrl,
    this.delegateId,
  });

  double get availableCredit => creditLimit - outstandingBalance;

  double get creditUsagePercent =>
      creditLimit > 0 ? (outstandingBalance / creditLimit * 100) : 0;

  bool get hasDebt => outstandingBalance > 0;

  String get statusLabel {
    switch (status) {
      case ClientStatus.active:
        return 'Actif';
      case ClientStatus.inactive:
        return 'Inactif';
      case ClientStatus.suspended:
        return 'Suspendu';
    }
  }

  String get businessTypeLabel {
    switch (businessType) {
      case BusinessType.retail:
        return 'Détaillant';
      case BusinessType.wholesaler:
        return 'Grossiste';
      case BusinessType.distributor:
        return 'Distributeur';
    }
  }

  String get initials {
    final words = name.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    final statusStr = (json['status'] as String? ?? 'active').toLowerCase();
    final ClientStatus status = statusStr == 'suspended' || statusStr == 'blocked'
        ? ClientStatus.suspended
        : statusStr == 'inactive'
            ? ClientStatus.inactive
            : ClientStatus.active;

    final bTypeStr = (json['client_type'] ?? json['clientType'] ?? 'retail').toString().toLowerCase();
    final BusinessType bType = (bTypeStr == 'wholesaler' || bTypeStr == 'wholesale')
        ? BusinessType.wholesaler
        : bTypeStr == 'distributor' || bTypeStr == 'corporate' || bTypeStr == 'government'
            ? BusinessType.distributor
            : BusinessType.retail;

    final lastOrderRaw = json['last_order_at'] ?? json['lastOrderDate'] ?? json['last_order_date'];
    final createdRaw = json['created_at'] ?? json['createdAt'];

    return Client(
      id: json['id']?.toString() ?? '',
      code: json['clientCode']?.toString() ?? json['client_code']?.toString() ?? json['code']?.toString() ?? 'CL-000',
      name: json['name']?.toString() ?? 'Client',
      region: json['region']?.toString() ?? '',
      wilaya: json['wilaya']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      whatsapp: json['whatsapp']?.toString(),
      status: status,
      businessType: bType,
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? (json['credit_limit'] as num?)?.toDouble() ?? 0.0,
      outstandingBalance: (json['outstandingBalance'] as num?)?.toDouble() ?? (json['outstanding_balance'] as num?)?.toDouble() ?? 0.0,
      totalOrders: (json['totalOrders'] as num?)?.toInt() ?? (json['total_orders'] as num?)?.toInt() ?? 0,
      totalRevenue: (json['totalSpent'] as num?)?.toDouble() ?? (json['total_spent'] as num?)?.toDouble() ?? (json['totalRevenue'] as num?)?.toDouble() ?? (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
      lastOrderDate: lastOrderRaw != null ? DateTime.tryParse(lastOrderRaw.toString()) : null,
      customerSince: createdRaw != null ? DateTime.tryParse(createdRaw.toString()) ?? DateTime.now() : DateTime.now(),
      delegateId: json['delegateId']?.toString() ?? json['delegate_id']?.toString(),
    );
  }
}
