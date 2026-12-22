import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/network/network_status.dart';
import 'package:gbserp/core/odoo/odoo_client.dart';
import 'package:gbserp/core/offline/sync/local_id.dart';
import 'package:gbserp/core/offline/sync/sync_engine.dart';
import 'package:gbserp/core/offline/sync/sync_queue.dart';
import 'package:gbserp/core/offline/sync/sync_sender.dart';
import 'package:gbserp/features/customer_request/domain/entities/customer_request.dart';
import 'package:gbserp/features/customer_request/domain/repositories/customer_request_repository.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:path_provider/path_provider.dart';

/// New-customer requests as Odoo `res.partner` records:
///
/// * Created **archived** (`active = false`) and tagged **"App request"**, with the signed-in user
///   as salesperson, so nobody can order for it before an admin has looked at it.
/// * The admin approves by un-archiving it (Contacts → Filters → Archived, tag "App request" →
///   Unarchive), after filling in what Odoo needs (customer code, pricelist, credit limit…). To
///   turn one down, the admin adds the tag **"App request: rejected"**.
/// * The shop photo becomes the customer's picture; documents are attached to the record; who asked,
///   the contact person and the note go in its Notes (with an `APP-<id>` reference, so a request
///   sent twice over a bad connection is created once).
/// * Offline the request waits in the sync queue and is sent by the sync engine ([pushQueued]).
class CustomerRequestRepositoryOdoo implements CustomerRequestRepository {
  CustomerRequestRepositoryOdoo({
    required OdooClient client,
    required Future<int?> Function() currentUserId,
    required Future<String?> Function() currentUserName,
    SyncQueue? queue,
    SyncEngine? engine,
    NetworkStatus? networkStatus,
  }) : _odoo = client,
       _uid = currentUserId,
       _userName = currentUserName,
       _queue = queue,
       _engine = engine,
       _network = networkStatus;

  final OdooClient _odoo;
  final Future<int?> Function() _uid;
  final Future<String?> Function() _userName;
  final SyncQueue? _queue;
  final SyncEngine? _engine;
  final NetworkStatus? _network;

  static const syncEntity = 'res.partner';
  static const syncEndpoint = 'odoo:res.partner/request';

  /// The tags an admin sees on requests.
  static const requestTag = 'App request';
  static const rejectedTag = 'App request: rejected';

  Map<String, Map<String, dynamic>>? _partnerFields;

  // --- Plumbing -------------------------------------------------------------------------------

  Future<Either<Failure, T>> _guard<T>(String what, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on OdooException catch (e) {
      developer.log('Odoo $what failed: $e', name: 'odoo');
      return Left(e.toFailure());
    } catch (e, stack) {
      developer.log('Odoo $what failed', error: e, stackTrace: stack, name: 'odoo');
      return Left(ServerFailure('$e'));
    }
  }

  Future<Map<String, Map<String, dynamic>>> _fields() async => _partnerFields ??= await _odoo.fieldsGet('res.partner');

  Future<bool> _has(String field) async => (await _fields()).containsKey(field);

  /// res.partner's "Customer Type" field, when it has one (a link to res.customer.type, or a
  /// selection).
  Future<MapEntry<String, Map<String, dynamic>>?> _customerTypeField() async => (await _fields()).entries
      .where((e) => '${e.value['string']}'.toLowerCase().replaceAll(' ', '') == 'customertype')
      .where((e) => e.value['type'] == 'many2one' || e.value['type'] == 'selection')
      .firstOrNull;

  /// The functional units field (`branch_ids`, to res.branch), when there is one.
  Future<MapEntry<String, Map<String, dynamic>>?> _unitsField() async {
    final fields = await _fields();
    final field = fields['branch_ids'];
    return field != null && field['type'] == 'many2many' ? MapEntry('branch_ids', field) : null;
  }

  static int? _id(dynamic v) => switch (v) {
    final int id => id,
    [final int id, ...] => id,
    _ => null,
  };

  static String _name(dynamic v) => switch (v) {
    [_, final name, ...] => '$name',
    _ => '',
  };

  static String _str(dynamic v) => v is String ? v : '';

  /// The last 10 digits of a number: "+8801712-345678" → "1712345678".
  static String _tail(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  static String _escape(String s) =>
      s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

  // --- Options --------------------------------------------------------------------------------

  @override
  Future<Either<Failure, CustomerRequestOptions>> getOptions() => _guard('request options', () async {
    final units = <RequestChoice>[];
    if (await _unitsField() case final field?) {
      final model = '${field.value['relation'] ?? ''}';
      if (model.isNotEmpty) {
        for (final r in await _odoo.searchRead(model, fields: const ['name'], order: 'name')) {
          units.add(RequestChoice(id: r['id'] as int, name: _str(r['name'])));
        }
      }
    }
    final types = <RequestChoice>[];
    if (await _customerTypeField() case final field?) {
      if (field.value['type'] == 'many2one') {
        final model = '${field.value['relation'] ?? ''}';
        if (model.isNotEmpty) {
          for (final r in await _odoo.searchRead(model, fields: const ['name'], order: 'id')) {
            types.add(RequestChoice(id: r['id'] as int, name: _str(r['name'])));
          }
        }
      } else {
        // A selection: the app's ids are the option's position.
        final options = field.value['selection'] as List? ?? const [];
        for (final (i, o) in options.indexed) {
          if (o is List && o.length > 1) types.add(RequestChoice(id: i + 1, name: '${o[1]}'));
        }
      }
    }
    return CustomerRequestOptions(functionalUnits: units, customerTypes: types);
  });

  // --- Similar customers ----------------------------------------------------------------------

  @override
  Future<Either<Failure, List<SimilarCustomer>>> findSimilar({required String name, required String mobile}) async {
    if (await _network?.isOnline() == false) return const Right([]);
    final result = await _guard('similar customers', () async {
      final tail = _tail(mobile);
      final phoneFields = [for (final f in const ['phone', 'mobile']) if (await _has(f)) f];
      final terms = <List<dynamic>>[
        if (name.trim().isNotEmpty) ['name', '=ilike', name.trim()],
        if (tail.length >= 8) for (final f in phoneFields) [f, 'ilike', tail],
      ];
      if (terms.isEmpty) return <SimilarCustomer>[];
      final domain = [for (var i = 1; i < terms.length; i++) '|', ...terms];
      final rows = await _odoo.call(
        'res.partner',
        'search_read',
        params: {
          'domain': domain,
          'fields': [...phoneFields, 'name', 'ref', 'user_id', 'active'],
          'limit': 5,
        },
        // Archived ones too: another salesperson's request still waiting.
        context: {'active_test': false},
      );
      return [
        for (final r in (rows as List).whereType<Map>())
          SimilarCustomer(
            name: _str(r['name']),
            code: _str(r['ref']),
            mobile: _str(r['mobile']).isNotEmpty ? _str(r['mobile']) : _str(r['phone']),
            salesperson: _name(r['user_id']),
            archived: r['active'] == false,
          ),
      ];
    });
    // Not being able to check is no reason to stop the request.
    return result.isLeft() ? const Right([]) : result;
  }

  // --- Send -----------------------------------------------------------------------------------

  @override
  Future<Either<Failure, CustomerRequestSent>> send(CustomerRequest request) => _guard('customer request', () async {
    final localId = LocalId.create();
    if (_queue == null || await _network?.isOnline() != false) {
      try {
        await _push(request, tag: 'APP-$localId');
        return CustomerRequestSent.sent;
      } on OdooException catch (e) {
        if (_queue == null || !OdooClient.isUnreachable(e)) rethrow;
      }
    }
    await _keepOnPhone(localId, request);
    return CustomerRequestSent.onPhone;
  });

  /// Into the sync queue; the photo and documents move into the app's own folder first (a picked
  /// file's temporary copy may be gone by the time it is sent).
  Future<void> _keepOnPhone(String localId, CustomerRequest request) async {
    final folder = Directory('${(await getApplicationDocumentsDirectory()).path}/pending_customers/$localId');
    await folder.create(recursive: true);
    Future<OrderAttachment?> keep(OrderAttachment a) async {
      final file = File(a.path);
      if (!file.existsSync()) return null;
      final copy = await file.copy('${folder.path}/${a.name.replaceAll(RegExp(r'[/\\]'), '_')}');
      return OrderAttachment(path: copy.path, name: a.name, size: a.size);
    }

    final kept = CustomerRequest(
      name: request.name,
      contactPerson: request.contactPerson,
      mobile: request.mobile,
      phone: request.phone,
      email: request.email,
      street: request.street,
      city: request.city,
      functionalUnitIds: request.functionalUnitIds,
      customerTypeId: request.customerTypeId,
      note: request.note,
      photo: request.photo == null ? null : await keep(request.photo!),
      documents: [
        for (final d in request.documents)
          if (await keep(d) case final k?) k,
      ],
    );
    await _queue!.add(
      SyncRequest.create(
        entity: syncEntity,
        endpoint: syncEndpoint,
        body: {
          'request': kept.toJson(),
          'tag': 'APP-$localId',
          'date': DateTime.now().toIso8601String(),
        },
        localId: localId,
        label: request.name,
      ),
    );
    _engine?.schedule();
    developer.log('Customer request ${request.name} kept on the phone ($localId)', name: 'odoo');
  }

  /// The sync engine's handler for [syncEndpoint].
  Future<SyncOutcome> pushQueued(Object? body, String operationId) async {
    if (body is! Map || body['request'] is! Map) return const SyncRejected('syncRejected');
    final request = CustomerRequest.fromJson(body['request'] as Map);
    try {
      final id = await _push(request, tag: '${body['tag'] ?? 'APP-$operationId'}');
      for (final a in [?request.photo, ...request.documents]) {
        try {
          final file = File(a.path);
          if (file.existsSync()) await file.delete();
        } catch (_) {}
      }
      return SyncDone('$id');
    } on OdooException catch (e) {
      if (e.transportToken case final token?) {
        return SyncRetryLater(token, offline: token == 'errorOnConnectivity' || token == 'errorOfflineNoData');
      }
      if (e.status == 401) return const SyncSignedOut();
      if (e.status == 0 || e.status >= 500) return SyncRetryLater(e.message.isEmpty ? 'dioInternalServerError' : e.message);
      return SyncRejected(e.message.isEmpty ? 'syncRejected' : e.message);
    }
  }

  /// Creates the archived, tagged customer (once per [tag]); returns its id.
  Future<int> _push(CustomerRequest r, {required String tag}) async {
    final fields = await _fields();

    // Sent before, its answer lost on the way: the same record.
    if (fields.containsKey('comment')) {
      final earlier = await _odoo.call(
        'res.partner',
        'search',
        params: {
          'domain': [
            ['comment', 'ilike', tag],
          ],
          'limit': 1,
        },
        context: {'active_test': false},
      );
      if (earlier is List && earlier.isNotEmpty && earlier.first is int) return earlier.first as int;
    }

    final uid = await _uid();
    final who = await _userName() ?? '';
    final tagId = await _tagId(requestTag);
    final country = await _bangladesh();

    final notes = [
      '<p><b>Requested from the GBSERP app</b>${who.isEmpty ? '' : ' by ${_escape(who)}'} '
          'on ${DateTime.now().toString().substring(0, 16)}.</p>',
      if (r.contactPerson.isNotEmpty) '<p>Contact person: ${_escape(r.contactPerson)}</p>',
      if (r.note.isNotEmpty) '<p>Note: ${_escape(r.note)}</p>',
      '<p>To approve: fill in the customer code, pricelist and credit limit, then Unarchive. '
          'To turn down: add the tag "$rejectedTag".</p>',
      '<p>Ref: $tag</p>',
    ].join();

    final values = <String, dynamic>{
      'name': r.name.trim(),
      if (fields.containsKey('is_company')) 'is_company': true,
      if (fields.containsKey('company_type')) 'company_type': 'company',
      if (fields.containsKey('mobile')) ...{
        'mobile': r.mobile,
        if (r.phone.isNotEmpty) 'phone': r.phone,
      } else
        'phone': r.mobile,
      if (r.email.isNotEmpty) 'email': r.email.trim(),
      'street': r.street.trim(),
      'city': r.city.trim(),
      'country_id': ?country,
      if (uid != null && uid > 0 && fields.containsKey('user_id')) 'user_id': uid,
      if (fields.containsKey('customer_rank')) 'customer_rank': 1,
      if (fields.containsKey('comment')) 'comment': notes,
      if (tagId != null && fields.containsKey('category_id'))
        'category_id': [
          [4, tagId],
        ],
      'active': false,
    };
    if (r.functionalUnitIds.isNotEmpty && await _unitsField() != null) {
      values['branch_ids'] = [
        [6, 0, r.functionalUnitIds],
      ];
    }
    if (r.customerTypeId case final typeId?) {
      if (await _customerTypeField() case final field?) {
        if (field.value['type'] == 'many2one') {
          values[field.key] = typeId;
        } else {
          final options = field.value['selection'] as List? ?? const [];
          if (typeId >= 1 && typeId <= options.length && options[typeId - 1] is List) {
            values[field.key] = (options[typeId - 1] as List).first;
          }
        }
      }
    }
    if (r.photo case final photo? when fields.containsKey('image_1920')) {
      final file = File(photo.path);
      if (file.existsSync()) values['image_1920'] = base64Encode(await file.readAsBytes());
    }

    final id = await _odoo.create('res.partner', values);
    developer.log('Customer request ${r.name}: res.partner $id (archived, waiting for approval)', name: 'odoo');

    for (final d in r.documents) {
      final file = File(d.path);
      if (!file.existsSync()) continue;
      await _odoo.create('ir.attachment', {
        'name': d.name,
        'datas': base64Encode(await file.readAsBytes()),
        'res_model': 'res.partner',
        'res_id': id,
      });
    }
    return id;
  }

  final Map<String, int?> _tags = {};

  /// The contact tag named [name], made when missing. Null when tags can't be read or made.
  Future<int?> _tagId(String name, {bool create = true}) async {
    if (_tags.containsKey(name)) return _tags[name];
    try {
      final found = await _odoo.searchRead(
        'res.partner.category',
        domain: [
          ['name', '=', name],
        ],
        fields: const ['name'],
        limit: 1,
      );
      final id = found.isNotEmpty
          ? found.first['id'] as int
          : create
          ? await _odoo.create('res.partner.category', {'name': name})
          : null;
      // Only a found tag is remembered: one missing now may be made by the next request.
      if (id != null) _tags[name] = id;
      return id;
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
      developer.log('Tag "$name" not available: $e', name: 'odoo');
      return null;
    }
  }

  int? _bd;

  Future<int?> _bangladesh() async {
    if (_bd != null) return _bd;
    try {
      final rows = await _odoo.searchRead(
        'res.country',
        domain: [
          ['code', '=', 'BD'],
        ],
        fields: const ['name'],
        limit: 1,
      );
      return _bd = rows.isEmpty ? null : rows.first['id'] as int;
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
      return null;
    }
  }

  // --- My requests ----------------------------------------------------------------------------

  @override
  Future<Either<Failure, List<RequestedCustomer>>> myRequests() async {
    final onPhone = await _requestsOnPhone();
    final result = await _guard('my customer requests', () async {
      final uid = await _uid();
      if (uid == null) return <RequestedCustomer>[];
      final tagId = await _tagId(requestTag, create: false);
      final rejectedId = await _tagId(rejectedTag, create: false);
      final fields = await _fields();
      // Tagged "App request", or (tag missing or removed) marked in its Notes by the app.
      final mine = <dynamic>[
        if (tagId != null && fields.containsKey('comment')) '|',
        if (tagId != null) ['category_id', 'in', [tagId]],
        if (fields.containsKey('comment')) ['comment', 'ilike', 'Requested from the GBSERP app'],
      ];
      if (mine.isEmpty) return <RequestedCustomer>[];
      final rows = await _odoo.call(
        'res.partner',
        'search_read',
        params: {
          'domain': [
            ...mine,
            // The app's calls run on one key, so the salesperson is what says whose it is.
            '|',
            ['user_id', '=', uid],
            ['create_uid', '=', uid],
          ],
          'fields': [
            for (final f in const ['name', 'ref', 'mobile', 'phone', 'street', 'city', 'active', 'category_id', 'create_date'])
              if (fields.containsKey(f)) f,
          ],
          'order': 'create_date desc',
          'limit': 100,
        },
        context: {'active_test': false},
      );
      return [
        for (final r in (rows as List).whereType<Map>())
          RequestedCustomer(
            id: r['id'] as int,
            name: _str(r['name']),
            code: _str(r['ref']),
            mobile: _str(r['mobile']).isNotEmpty ? _str(r['mobile']) : _str(r['phone']),
            address: [_str(r['street']), _str(r['city'])].where((s) => s.isNotEmpty).join(', '),
            date: DateTime.tryParse('${_str(r['create_date']).replaceFirst(' ', 'T')}Z')?.toLocal() ?? DateTime.now(),
            status: r['active'] == true
                ? CustomerRequestStatus.approved
                : rejectedId != null && (r['category_id'] as List? ?? const []).contains(rejectedId)
                ? CustomerRequestStatus.rejected
                : CustomerRequestStatus.pending,
          ),
      ];
    });
    return result.fold(
      // Offline: at least the ones on the phone.
      (failure) => onPhone.isEmpty ? Left(failure) : Right(onPhone),
      (server) => Right([...onPhone, ...server]),
    );
  }

  Future<List<RequestedCustomer>> _requestsOnPhone() async {
    final queue = _queue;
    if (queue == null) return const [];
    final tasks = await queue.watchEntity(syncEntity).first;
    return [
      for (final task in tasks.reversed)
        if (task.body case final String json)
          if (jsonDecode(json) case {'request': final Map<dynamic, dynamic> r} && final Map<dynamic, dynamic> body)
            RequestedCustomer(
              id: -task.id,
              name: '${r['name'] ?? ''}',
              mobile: '${r['mobile'] ?? ''}',
              address: ['${r['street'] ?? ''}', '${r['city'] ?? ''}'].where((s) => s.isNotEmpty).join(', '),
              date: DateTime.tryParse('${body['date']}') ?? DateTime.now(),
              status: CustomerRequestStatus.onPhone,
            ),
    ];
  }
}
