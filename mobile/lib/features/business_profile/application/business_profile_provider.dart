import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/business_profile/data/business_profile_repository.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';

final businessProfileRepositoryProvider = Provider<BusinessProfileRepository>((
  ref,
) {
  return ApiBusinessProfileRepository(ref.watch(apiClientProvider));
});

final ownedBusinessProvider = FutureProvider<OwnerBusiness?>((ref) async {
  final businesses = await ref
      .watch(businessProfileRepositoryProvider)
      .getMyBusinesses();
  return businesses.isEmpty ? null : businesses.first;
});

final managedServicesProvider =
    FutureProvider.family<List<ManagedService>, String>((ref, businessId) {
      return ref
          .watch(businessProfileRepositoryProvider)
          .getManagedServices(businessId);
    });
