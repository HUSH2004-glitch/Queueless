import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/discovery/data/business.dart';

final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) {
  return ApiDiscoveryRepository(ref.watch(apiClientProvider));
});

final businessSearchProvider =
    FutureProvider.family<
      List<BusinessSummary>,
      ({String query, String? category})
    >((ref, filters) {
      return ref
          .watch(discoveryRepositoryProvider)
          .searchBusinesses(query: filters.query, category: filters.category);
    });

final businessDetailsProvider = FutureProvider.family<BusinessDetails, String>((
  ref,
  businessId,
) {
  return ref.watch(discoveryRepositoryProvider).getBusinessDetails(businessId);
});

abstract interface class DiscoveryRepository {
  Future<List<BusinessSummary>> searchBusinesses({
    String query,
    String? category,
  });

  Future<BusinessDetails> getBusinessDetails(String businessId);
}

class ApiDiscoveryRepository implements DiscoveryRepository {
  const ApiDiscoveryRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<BusinessSummary>> searchBusinesses({
    String query = '',
    String? category,
  }) async {
    final params = <String, Object?>{};
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (category != null) params['category'] = category;
    final response = await _apiClient.getList(
      'businesses',
      queryParameters: params,
    );
    return response.map(BusinessSummary.fromJson).toList(growable: false);
  }

  @override
  Future<BusinessDetails> getBusinessDetails(String businessId) async {
    final results = await Future.wait([
      _apiClient.get('businesses/$businessId'),
      _apiClient.getList('businesses/$businessId/services'),
    ]);
    final business = BusinessSummary.fromJson(
      results[0] as Map<String, dynamic>,
    );
    final services = (results[1] as List<Map<String, dynamic>>)
        .map(BusinessService.fromJson)
        .toList(growable: false);
    return BusinessDetails(business: business, services: services);
  }
}
