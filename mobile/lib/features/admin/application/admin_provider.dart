import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_models.dart';
import '../data/admin_repository.dart';
final adminOverviewProvider = FutureProvider.autoDispose<AdminOverview>((ref) => ref.watch(adminRepositoryProvider).overview());
final adminUsersProvider = FutureProvider.autoDispose.family<List<AdminUser>, String>((ref, search) => ref.watch(adminRepositoryProvider).users(search: search));
final adminBusinessesProvider = FutureProvider.autoDispose.family<List<AdminBusiness>, String>((ref, search) => ref.watch(adminRepositoryProvider).businesses(search: search));
final adminAuditProvider = FutureProvider.autoDispose<List<AdminAudit>>((ref) => ref.watch(adminRepositoryProvider).audit());
