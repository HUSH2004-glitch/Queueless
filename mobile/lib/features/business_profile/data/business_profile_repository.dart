import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';

abstract interface class BusinessProfileRepository {
  Future<List<OwnerBusiness>> getMyBusinesses();

  Future<OwnerBusiness> createBusiness(Map<String, Object?> data);

  Future<OwnerBusiness> updateBusiness(
    String businessId,
    Map<String, Object?> data,
  );

  Future<List<ManagedService>> getManagedServices(String businessId);

  Future<ManagedService> createService(
    String businessId,
    Map<String, Object?> data,
  );

  Future<ManagedService> updateService(
    String serviceId,
    Map<String, Object?> data,
  );
}

class ApiBusinessProfileRepository implements BusinessProfileRepository {
  const ApiBusinessProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<OwnerBusiness>> getMyBusinesses() async {
    final response = await _apiClient.getList('businesses/mine');
    return response.map(OwnerBusiness.fromJson).toList(growable: false);
  }

  @override
  Future<OwnerBusiness> createBusiness(Map<String, Object?> data) async {
    return OwnerBusiness.fromJson(
      await _apiClient.post('businesses', data: data),
    );
  }

  @override
  Future<OwnerBusiness> updateBusiness(
    String businessId,
    Map<String, Object?> data,
  ) async {
    return OwnerBusiness.fromJson(
      await _apiClient.patch('businesses/$businessId', data: data),
    );
  }

  @override
  Future<List<ManagedService>> getManagedServices(String businessId) async {
    final response = await _apiClient.getList(
      'businesses/$businessId/services/manage',
    );
    return response.map(ManagedService.fromJson).toList(growable: false);
  }

  @override
  Future<ManagedService> createService(
    String businessId,
    Map<String, Object?> data,
  ) async {
    return ManagedService.fromJson(
      await _apiClient.post('businesses/$businessId/services', data: data),
    );
  }

  @override
  Future<ManagedService> updateService(
    String serviceId,
    Map<String, Object?> data,
  ) async {
    return ManagedService.fromJson(
      await _apiClient.patch('services/$serviceId', data: data),
    );
  }
}
