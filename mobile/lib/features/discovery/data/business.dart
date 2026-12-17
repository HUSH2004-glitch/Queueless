/// Business categories matching the backend `BusinessCategory` enum.
enum BusinessCategory {
  barber('BARBER'),
  salon('SALON'),
  clinic('CLINIC'),
  repair('REPAIR'),
  government('GOVERNMENT'),
  other('OTHER');

  const BusinessCategory(this.apiValue);

  final String apiValue;
}

class BusinessSummary {
  const BusinessSummary({
    required this.id,
    required this.name,
    this.nameUr,
    required this.category,
    required this.isActive,
    this.queueId,
    this.description,
    this.descriptionUr,
    this.address,
    this.phone,
    this.queueStatus,
    this.distanceKm,
  });

  final String id;
  final String? queueId;
  final String name;
  final String? nameUr;
  final String category;
  final bool isActive;
  final String? description;
  final String? descriptionUr;
  final String? address;
  final String? phone;
  final String? queueStatus;
  final double? distanceKm;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) {
    return BusinessSummary(
      id: json['id'] as String,
      queueId: json['queue_id'] as String?,
      name: json['name'] as String,
      nameUr: json['name_ur'] as String?,
      category: json['category'] as String,
      isActive: json['is_active'] as bool,
      description: json['description'] as String?,
      descriptionUr: json['description_ur'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      queueStatus: json['queue_status'] as String?,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
    );
  }
}

class BusinessService {
  const BusinessService({
    required this.id,
    required this.businessId,
    required this.name,
    this.nameUr,
    required this.expectedDurationMin,
    required this.isActive,
  });

  final String id;
  final String businessId;
  final String name;
  final String? nameUr;
  final int expectedDurationMin;
  final bool isActive;

  factory BusinessService.fromJson(Map<String, dynamic> json) {
    return BusinessService(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      name: json['name'] as String,
      nameUr: json['name_ur'] as String?,
      expectedDurationMin: json['expected_duration_min'] as int,
      isActive: json['is_active'] as bool,
    );
  }
}

class BusinessDetails {
  const BusinessDetails({required this.business, required this.services});

  final BusinessSummary business;
  final List<BusinessService> services;
}
