class OwnerBusiness {
  const OwnerBusiness({
    required this.id,
    required this.queueId,
    required this.name,
    required this.category,
    required this.isActive,
    this.description,
    this.address,
    this.phone,
  });

  final String id;
  final String queueId;
  final String name;
  final String category;
  final bool isActive;
  final String? description;
  final String? address;
  final String? phone;

  factory OwnerBusiness.fromJson(Map<String, dynamic> json) {
    return OwnerBusiness(
      id: json['id'] as String,
      queueId: json['queue_id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      isActive: json['is_active'] as bool,
      description: json['description'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
    );
  }
}

class ManagedService {
  const ManagedService({
    required this.id,
    required this.businessId,
    required this.name,
    required this.expectedDurationMin,
    required this.isActive,
  });

  final String id;
  final String businessId;
  final String name;
  final int expectedDurationMin;
  final bool isActive;

  factory ManagedService.fromJson(Map<String, dynamic> json) {
    return ManagedService(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      name: json['name'] as String,
      expectedDurationMin: json['expected_duration_min'] as int,
      isActive: json['is_active'] as bool,
    );
  }
}
