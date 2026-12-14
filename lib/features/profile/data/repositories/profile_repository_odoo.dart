import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/odoo/odoo_client.dart';
import 'package:gbserp/features/profile/domain/entities/user_profile.dart';
import 'package:gbserp/features/profile/domain/repositories/profile_repository.dart';

/// The profile from the user's `res.users` record. Fields this server lacks are skipped, so the
/// same code runs on any Odoo.
class ProfileRepositoryOdoo implements ProfileRepository {
  ProfileRepositoryOdoo({required OdooClient client, required Future<int?> Function() currentUserId})
    : _odoo = client,
      _uid = currentUserId;

  final OdooClient _odoo;
  final Future<int?> Function() _uid;
  Map<String, Map<String, dynamic>>? _fields;
  Map<String, Map<String, dynamic>>? _partnerFields;

  /// Thrown back as the failure when Odoo answers "saved" but keeps the old number.
  static const notSaved = 'profileNotSaved';

  static const _model = 'res.users';
  static const _wanted = [
    'name',
    'login',
    'partner_id',
    'email',
    'phone',
    'mobile',
    'image_128',
    'company_id',
    'sale_team_id',
    'job_title',
    'branch_ids',
    'branch_id',
    'operating_unit_ids',
    'default_operating_unit_id',
  ];

  @override
  Future<Either<Failure, UserProfile>> load() => _guard(_read);

  /// Email and phones live on the user's contact (`res.partner`): they are written there, then read
  /// back — a number Odoo didn't keep is reported, not silently dropped.
  @override
  Future<Either<Failure, UserProfile>> updateContact({
    required String email,
    required String phone,
    required String mobile,
  }) async {
    final result = await _guard(() async {
      final uid = await _signedIn();
      final user = (await _odoo.read(_model, [uid], fields: const ['partner_id'])).firstOrNull;
      final partnerId = switch (user?['partner_id']) {
        [final int id, ...] => id,
        _ => null,
      };
      final fields = partnerId == null ? await _fieldsOfUser() : await _fieldsOfPartner();
      final values = {
        if (fields.containsKey('email')) 'email': email.trim(),
        if (fields.containsKey('phone')) 'phone': phone.trim(),
        if (fields.containsKey('mobile')) 'mobile': mobile.trim(),
      };
      developer.log('Profile save ${partnerId == null ? 'res.users $uid' : 'res.partner $partnerId'}: $values', name: 'odoo');
      await _odoo.call(
        partnerId == null ? _model : 'res.partner',
        'write',
        ids: [partnerId ?? uid],
        params: {'vals': values},
      );
      return (await _read(), values);
    });

    return result.fold<Either<Failure, UserProfile>>((failure) => Left(failure), (saved) {
      final (profile, values) = saved;
      // Odoo may reformat a number (+880 …): compare the last ten digits.
      String tail(String s) {
        final d = s.replaceAll(RegExp(r'\D'), '');
        return d.length > 10 ? d.substring(d.length - 10) : d;
      }

      final lost = [
        if (values.containsKey('phone') && tail(profile.phone) != tail(phone)) 'phone',
        if (values.containsKey('mobile') && tail(profile.mobile) != tail(mobile)) 'mobile',
        if (values.containsKey('email') && profile.email.trim().toLowerCase() != email.trim().toLowerCase()) 'email',
      ];
      if (lost.isNotEmpty) {
        developer.log('Profile: Odoo did not keep $lost', name: 'odoo');
        return const Left(ServerFailure(notSaved));
      }
      return Right(profile);
    });
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Right(await body());
    } on OdooException catch (e) {
      developer.log('Odoo profile failed: $e', name: 'odoo');
      return Left(e.toFailure());
    } catch (e, stack) {
      developer.log('Odoo profile failed', error: e, stackTrace: stack, name: 'odoo');
      return Left(ServerFailure('$e'));
    }
  }

  Future<int> _signedIn() async {
    final uid = await _uid();
    if (uid == null || uid <= 0) throw const OdooException(status: 401, message: 'Not signed in');
    return uid;
  }

  Future<Map<String, Map<String, dynamic>>> _fieldsOfUser() async => _fields ??= await _odoo.fieldsGet(_model);

  Future<Map<String, Map<String, dynamic>>> _fieldsOfPartner() async =>
      _partnerFields ??= await _odoo.fieldsGet('res.partner');

  Future<UserProfile> _read() async {
    final uid = await _signedIn();
    final fields = await _fieldsOfUser();
    final rows = await _odoo.read(_model, [uid], fields: [for (final f in _wanted) if (fields.containsKey(f)) f]);
    if (rows.isEmpty) throw const OdooException(status: 404);
    final row = rows.first;

    // Functional and operating units: the user's list, else their single default.
    final units = await _names(fields, row, 'branch_ids');
    final operating = await _names(fields, row, 'operating_unit_ids');

    return UserProfile(
      id: uid,
      name: _str(row['name']),
      login: _str(row['login']),
      email: _str(row['email']),
      phone: _str(row['phone']),
      mobile: _str(row['mobile']),
      photo: switch (row['image_128']) {
        final String b64 when b64.isNotEmpty => base64Decode(b64),
        _ => null,
      },
      company: _name(row['company_id']),
      salesTeam: _name(row['sale_team_id']),
      jobTitle: _str(row['job_title']),
      functionalUnits: units.isNotEmpty ? units : [if (_name(row['branch_id']).isNotEmpty) _name(row['branch_id'])],
      operatingUnits: operating.isNotEmpty
          ? operating
          : [if (_name(row['default_operating_unit_id']).isNotEmpty) _name(row['default_operating_unit_id'])],
      role: await _role(uid),
      hasMobile: (await _fieldsOfPartner()).containsKey('mobile') || fields.containsKey('mobile'),
    );
  }

  /// The names behind a many2many of ids.
  Future<List<String>> _names(Map<String, Map<String, dynamic>> fields, Map<String, dynamic> row, String field) async {
    final relation = fields[field]?['relation'];
    final ids = [if (row[field] is List) for (final id in row[field] as List) if (id is int) id];
    if (relation is! String || ids.isEmpty) return const [];
    try {
      final rows = await _odoo.read(relation, ids, fields: const ['display_name']);
      return [for (final r in rows) _str(r['display_name'])];
    } on OdooException {
      return const [];
    }
  }

  /// Their job, highest first: approving orders as a divisional or zonal manager, Odoo's Sales
  /// Administrator or "All Documents" groups, else a salesperson.
  Future<ProfileRole> _role(int uid) async {
    Future<bool> approves(String field) async {
      try {
        final count = await _odoo.call('sale.order', 'search_count', params: {
          'domain': [
            [field, '=', uid],
          ],
          'limit': 1,
        });
        return count is int && count > 0;
      } on OdooException {
        return false;
      }
    }

    Future<bool> inGroup(String group) async {
      try {
        return await _odoo.call(_model, 'has_group', ids: [uid], params: {'group_ext_id': group}) == true;
      } on OdooException {
        return false;
      }
    }

    if (await approves('divisional_manager_id')) return ProfileRole.divisionalManager;
    if (await approves('zonal_manager_id')) return ProfileRole.zonalManager;
    if (await inGroup('sales_team.group_sale_manager')) return ProfileRole.salesManager;
    if (await inGroup('sales_team.group_sale_salesman_all_leads')) return ProfileRole.teamLead;
    return ProfileRole.salesperson;
  }

  static String _str(dynamic v) => v is String ? v : '';

  static String _name(dynamic v) => switch (v) {
    [_, final String name, ...] => name,
    _ => '',
  };
}
