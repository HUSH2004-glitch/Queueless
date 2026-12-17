import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'admin_models.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) => ApiAdminRepository(ref.watch(apiClientProvider)));
abstract interface class AdminRepository {
  Future<AdminOverview> overview(); Future<List<AdminUser>> users({String? search}); Future<List<AdminBusiness>> businesses({String? search}); Future<List<AdminAudit>> audit();
  Future<AdminUser> setUserSuspended(String id, {required bool suspended, required String reason});
  Future<AdminBusiness> updateBusiness(String id, {bool? suspended, bool? verified, required String reason});
}
class ApiAdminRepository implements AdminRepository {
  const ApiAdminRepository(this._api); final ApiClient _api;
  @override Future<AdminOverview> overview() async => AdminOverview.fromJson(await _api.get('admin/overview'));
  @override Future<List<AdminUser>> users({String? search}) async => _users(await _api.get('admin/users', queryParameters: {'search': search, 'limit': 100}));
  @override Future<List<AdminBusiness>> businesses({String? search}) async { final json = await _api.get('admin/businesses', queryParameters: {'search': search, 'limit': 100}); return ((json['items'] as List<dynamic>?) ?? const []).map((e) => AdminBusiness.fromJson(e as Map<String, dynamic>)).toList(growable: false); }
  List<AdminUser> _users(Map<String, dynamic> json) => ((json['items'] as List<dynamic>?) ?? const []).map((e) => AdminUser.fromJson(e as Map<String, dynamic>)).toList(growable: false);
  @override Future<List<AdminAudit>> audit() async => (await _api.getList('admin/audit')).map(AdminAudit.fromJson).toList(growable: false);
  @override Future<AdminUser> setUserSuspended(String id, {required bool suspended, required String reason}) async => AdminUser.fromJson(await _api.patch('admin/users/$id?suspended=$suspended', data: {'reason': reason}));
  @override Future<AdminBusiness> updateBusiness(String id, {bool? suspended, bool? verified, required String reason}) async { final query = <String>[]; if (suspended != null) query.add('suspended=$suspended'); if (verified != null) query.add('verified=$verified'); final suffix = query.isEmpty ? '' : '?${query.join('&')}'; return AdminBusiness.fromJson(await _api.patch('admin/businesses/$id$suffix', data: {'reason': reason})); }
}
