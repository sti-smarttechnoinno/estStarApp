enum ClientStatus { active, inactive, suspended }

class Client {
  final String id;
  final String code;
  final String name;
  final String region;
  final String wilaya;
  final String address;
  final String phone;
  final ClientStatus status;

  const Client({
    required this.id,
    required this.code,
    required this.name,
    required this.region,
    required this.wilaya,
    required this.address,
    required this.phone,
    this.status = ClientStatus.active,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? json['client_code']?.toString() ?? '',
      name: json['name']?.toString() ?? json['company_name']?.toString() ?? '',
      region: json['region']?.toString() ?? '',
      wilaya: json['wilaya']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      status: ClientStatus.active,
    );
  }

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
}
