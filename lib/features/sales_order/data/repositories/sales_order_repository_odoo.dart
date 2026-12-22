import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:gbserp/core/common/auth/user_scope.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/network/network_status.dart';
import 'package:gbserp/core/odoo/odoo_client.dart';
import 'package:gbserp/core/offline/cache/cache_store.dart';
import 'package:gbserp/core/offline/sync/local_id.dart';
import 'package:gbserp/core/offline/sync/sync_engine.dart';
import 'package:gbserp/core/offline/sync/sync_queue.dart';
import 'package:gbserp/core/offline/sync/sync_sender.dart';
import 'package:gbserp/features/sales_order/data/odoo/sale_order_schema.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/domain/repositories/sales_order_repository.dart';
import 'package:path_provider/path_provider.dart';

/// Sales orders on the Odoo server, through the External JSON-2 API ([OdooClient]).
///
/// * Customers are `res.partner` companies (with their invoice / delivery addresses), products are
///   saleable `product.product`s, and the form's choices are read from the records the order's
///   fields point at.
/// * The custom fields (sales channel, type, VAT / bonded, operating unit, commission…) are found
///   by [SaleOrderSchema]; what this server doesn't have is left out.
/// * A new order is created as a draft with the signed-in user as salesperson. "Submit for
///   approval" calls the order form's own approval button (found in its view), or `action_confirm`.
/// * **Offline:** reads come from what [OdooClient] saved. A new order made while the server can't
///   be reached is kept in the sync queue ([SyncQueue]) and shown at the top of the list as "Saved
///   on phone"; the sync engine sends it ([pushQueued]) as soon as the server answers again.
class SalesOrderRepositoryOdoo implements SalesOrderRepository {
  SalesOrderRepositoryOdoo({
    required OdooClient client,
    required Future<int?> Function() currentUserId,
    Future<String?> Function()? currentUserName,
    SyncQueue? queue,
    SyncEngine? engine,
    NetworkStatus? networkStatus,
    CacheStore? cache,
    UserScope? scope,
  }) : _odoo = client,
       _uid = currentUserId,
       _userName = currentUserName,
       _queue = queue,
       _engine = engine,
       _network = networkStatus,
       _cache = cache,
       _scope = scope;

  final OdooClient _odoo;
  final Future<int?> Function() _uid;
  final Future<String?> Function()? _userName;
  final SyncQueue? _queue;
  final SyncEngine? _engine;
  final NetworkStatus? _network;
  final CacheStore? _cache;

  /// Whose orders the lists show (own, zone, division); own without it.
  final UserScope? _scope;

  /// Every customer seen online (their record and addresses), kept on the phone for offline search.
  static const _customerBook = 'odoo:book:customers';
  static const _customerBookMax = 5000;

  /// The sync queue's entity and endpoint for an order made offline.
  static const syncEntity = 'sale.order';
  static const syncEndpoint = 'odoo:sale.order/save';

  SaleOrderSchema? _schema;
  final Map<String, Map<String, Map<String, dynamic>>> _fieldsByModel = {};
  SalesOrderOptions? _options;

  /// For a selection-backed choice: the option id the app shows → the value Odoo stores.
  final Map<OrderFieldKey, Map<int, String>> _selectionValues = {};

  String? _submitMethod;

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

  Future<SaleOrderSchema> _loadSchema() async {
    final known = _schema;
    if (known != null) return known;
    final schema = SaleOrderSchema(order: await _fields('sale.order'), line: await _fields('sale.order.line'));
    developer.log('sale.order fields found: ${schema.describe()}', name: 'odoo');
    return _schema = schema;
  }

  Future<Map<String, Map<String, dynamic>>> _fields(String model) async =>
      _fieldsByModel[model] ??= await _odoo.fieldsGet(model);

  Future<List<String>> _existing(String model, Iterable<String> wanted) async {
    final fields = await _fields(model);
    return [
      for (final f in wanted)
        if (fields.containsKey(f)) f,
    ];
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

  static double _num(dynamic v) => v is num ? v.toDouble() : 0.0;

  /// Odoo sends datetimes in UTC as "2026-12-08 07:20:00" and dates as "2026-12-08".
  static DateTime? _date(dynamic v) {
    if (v is! String || v.isEmpty) return null;
    final iso = v.contains(' ') ? '${v.replaceFirst(' ', 'T')}Z' : v;
    final parsed = DateTime.tryParse(iso);
    return v.contains(' ') ? parsed?.toLocal() : parsed;
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// "[AXC-0007] AARON DENIM LTD." → ("AXC-0007", "AARON DENIM LTD.")
  static (String, String) _codeAndName(String display) {
    final match = RegExp(r'^\[(.+?)\]\s*(.*)$').firstMatch(display);
    return match == null ? ('', display) : (match.group(1)!, match.group(2)!);
  }

  static String _plain(dynamic html) => _str(html)
      .replaceAll(RegExp(r'<br\s*/?>|</p>|</li>|</div>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .trim();

  // --- Choices --------------------------------------------------------------------------------

  /// The records a many2one points at, or a selection's values, as options.
  Future<List<OrderOption>> _choices(OrderFieldKey key) async {
    final field = (await _loadSchema()).order(key);
    if (field == null) return const [];
    if (field.isSelection) {
      _selectionValues[key] = {for (final (i, (value, _)) in field.selection.indexed) i + 1: value};
      return [for (final (i, (_, label)) in field.selection.indexed) OrderOption(id: i + 1, name: label)];
    }
    final relation = field.relation;
    if (!field.isMany2one || relation == null) return const [];
    return _records(relation);
  }

  /// The sales channels, each with its functional unit(s) as [OrderOption.groups], so the form
  /// offers only the customer's own.
  Future<List<OrderOption>> _channelsWithUnits() async {
    final channels = await _choices(OrderFieldKey.salesChannel);
    final relation = (await _loadSchema()).order(OrderFieldKey.salesChannel)?.relation;
    if (channels.isEmpty || relation == null) return channels;
    try {
      final unitField = (await _existing(relation, const [
        'functional_unit',
        'functional_unit_id',
        'branch_id',
      ])).firstOrNull;
      if (unitField == null) return channels;
      // The web picks the channel by functional unit + customer type + region: read all three.
      final extra = await _existing(relation, const ['customer_type', 'region_type']);
      final rows = await _odoo.searchRead(
        relation,
        domain: const [],
        fields: [unitField, ...extra],
        limit: 200,
        order: 'id',
      );
      final info = {for (final r in rows) r['id'] as int: r};

      // Which Sales Processes (functional unit + customer type) ask for a document on submit.
      final needsDocs = <String>{};
      try {
        final processFields = await _fields('sale.process.config');
        if (processFields.containsKey('document_required')) {
          for (final p in await _odoo.searchRead(
            'sale.process.config',
            fields: const ['branch_id', 'customer_type_id', 'document_required', 'state'],
          )) {
            if (p['document_required'] == true && p['state'] != 'cancel') {
              needsDocs.add('${_id(p['branch_id'])}/${_norm(_name(p['customer_type_id']))}');
            }
          }
        }
      } on OdooException catch (e) {
        if (OdooClient.isUnreachable(e)) rethrow;
        developer.log('Sales processes not readable: $e', name: 'odoo');
      }
      final units = {
        for (final r in rows)
          r['id'] as int: switch (r[unitField]) {
            [final int id, ...] => [id],
            final List<dynamic> ids => [
              for (final id in ids)
                if (id is int) id,
            ],
            _ => const <int>[],
          },
      };
      return [
        for (final c in channels)
          OrderOption(
            id: c.id,
            name: c.name,
            groups: units[c.id] ?? const [],
            customerType: _name(info[c.id]?['customer_type']).isNotEmpty
                ? _name(info[c.id]?['customer_type'])
                : _str(info[c.id]?['customer_type']),
            region: _str(info[c.id]?['region_type']),
            requiresDocuments: [
              for (final unit in units[c.id] ?? const <int>[])
                '$unit/${_norm(_name(info[c.id]?['customer_type']).isNotEmpty ? _name(info[c.id]?['customer_type']) : _str(info[c.id]?['customer_type']))}',
            ].any(needsDocs.contains),
          ),
      ];
    } on OdooException {
      return channels;
    }
  }

  Future<List<OrderOption>> _records(String model, {List<dynamic> domain = const []}) async {
    final rows = await _odoo.searchRead(model, domain: domain, fields: const ['display_name'], limit: 200, order: 'id');
    return [for (final r in rows) OrderOption(id: r['id'] as int, name: _str(r['display_name']))];
  }

  /// A choice as the value to write: the record id, or the selection's stored value.
  Object? _writeValue(OrderFieldKey key, OrderOption? option) {
    if (option == null) return null;
    final selection = _selectionValues[key];
    return selection == null ? option.id : selection[option.id];
  }

  /// The selection value (or boolean) for a two-way choice, recognising "Non …" as the negative.
  static Object? _twoWay(OdooField field, {required bool positive, required String word}) {
    if (field.isBoolean) return positive;
    for (final (value, label) in field.selection) {
      final text = '$value $label'.toLowerCase();
      final negative = text.contains('non') || text.contains('not ');
      if (text.contains(word) && negative != positive) return value;
    }
    return null;
  }

  static bool? _readTwoWay(OdooField field, dynamic value) {
    if (field.isBoolean) return value == true;
    if (value is! String) return null;
    final label = field.selection.where((s) => s.$1 == value).map((s) => s.$2).firstOrNull ?? value;
    final text = '$value $label'.toLowerCase();
    return !(text.contains('non') || text.contains('not '));
  }

  @override
  Future<Either<Failure, SalesOrderOptions>> getOptions() => _guard('options', () async {
    // Read each time the form opens (offline the client's cache answers), so a new pricelist,
    // type or channel on the server shows without restarting the app.
    final types = await _choices(OrderFieldKey.type);
    final schema = await _loadSchema();
    final paymentTerms = schema.hasOrder('payment_term_id')
        ? await _records(schema.orderFields['payment_term_id']!.relation ?? 'account.payment.term')
        : const <OrderOption>[];

    return _options = SalesOrderOptions(
      salesChannels: await _channelsWithUnits(),
      types: [
        for (final t in types) OrderType(id: t.id, name: t.name, isCredit: t.name.toLowerCase().contains('credit')),
      ],
      pricelists: await _pricelists(),
      deliveryModes: await _choices(OrderFieldKey.deliveryMode),
      operatingUnits: await _myOperatingUnits(),
      paymentTerms: paymentTerms,
    );
  });

  /// The pricelists with their fixed prices per product (items on a template apply to all its
  /// variants). A product a pricelist has no fixed price for has "no existing price".
  Future<List<Pricelist>> _pricelists() async {
    final rows = await _odoo.searchRead('product.pricelist', fields: const ['display_name', 'currency_id'], limit: 100);
    final prices = <int, Map<int, double>>{for (final r in rows) r['id'] as int: {}};
    try {
      final items = await _odoo.searchRead(
        'product.pricelist.item',
        domain: [
          ['pricelist_id', 'in', prices.keys.toList()],
          ['compute_price', '=', 'fixed'],
        ],
        fields: await _existing('product.pricelist.item', const [
          'pricelist_id',
          'applied_on',
          'product_id',
          'product_tmpl_id',
          'fixed_price',
        ]),
      );
      final templates = {for (final i in items) ?_id(i['product_tmpl_id'])};
      final variantsOf = <int, List<int>>{};
      if (templates.isNotEmpty) {
        final variants = await _odoo.searchRead(
          'product.product',
          domain: [
            ['product_tmpl_id', 'in', templates.toList()],
          ],
          fields: const ['product_tmpl_id'],
        );
        for (final v in variants) {
          (variantsOf[_id(v['product_tmpl_id'])!] ??= []).add(v['id'] as int);
        }
      }
      for (final item in items) {
        final pricelist = prices[_id(item['pricelist_id'])];
        if (pricelist == null) continue;
        final price = _num(item['fixed_price']);
        if (_id(item['product_id']) case final product?) {
          pricelist[product] = price;
        } else if (_id(item['product_tmpl_id']) case final template?) {
          for (final variant in variantsOf[template] ?? const <int>[]) {
            pricelist.putIfAbsent(variant, () => price);
          }
        }
      }
    } on OdooException catch (e) {
      developer.log('Pricelist items not readable: $e', name: 'odoo');
    }
    return [
      for (final r in rows)
        Pricelist(
          id: r['id'] as int,
          name: _str(r['display_name']),
          currency: _name(r['currency_id']).isEmpty ? 'BDT' : _name(r['currency_id']),
          prices: prices[r['id']]!,
        ),
    ];
  }

  // --- Customers and products -----------------------------------------------------------------

  /// The customer's balance and credit limit as this server works them out for an order (its own
  /// credit module: unpaid invoices, undelivered orders…), through a dry-run `onchange` of a new
  /// order for them. Falls back to the customer record's figures (also offline).
  @override
  Future<Either<Failure, Customer>> refreshCredit(Customer customer) async {
    try {
      final schema = await _loadSchema();
      final balanceField = ['customer_balance'].where(schema.hasOrder).firstOrNull;
      final limitField = ['credit_limit'].where(schema.hasOrder).firstOrNull;
      if (balanceField == null || limitField == null) return Right(customer);
      final result = await _odoo.call(
        'sale.order',
        'onchange',
        params: {
          'values': {'partner_id': customer.id},
          'field_names': ['partner_id'],
          'fields_spec': {balanceField: <String, dynamic>{}, limitField: <String, dynamic>{}},
        },
      );
      final value = result is Map && result['value'] is Map ? result['value'] as Map : const {};
      if (!value.containsKey(balanceField) && !value.containsKey(limitField)) return Right(customer);
      developer.log('Credit of ${customer.name}: ${value[balanceField]} / ${value[limitField]}', name: 'odoo');
      return Right(
        customer.withCredit(
          balance: value.containsKey(balanceField) ? _num(value[balanceField]) : customer.balance,
          creditLimit: value.containsKey(limitField) ? _num(value[limitField]) : customer.creditLimit,
        ),
      );
    } catch (e) {
      developer.log('Credit of ${customer.name} not read: $e', name: 'odoo');
      return Right(customer);
    }
  }

  @override
  Future<double?> priceOf({
    required Customer customer,
    int? pricelistId,
    required int productId,
    required double qty,
  }) async {
    if (customer.isNone || qty <= 0) return null;
    try {
      // A dry run of the web's form: the customer, the pricelist and one line. Odoo fills the
      // line's price_unit from its pricelist rules, exactly as on the web. Nothing is saved.
      final result = await _odoo.call(
        'sale.order',
        'onchange',
        params: {
          'values': {
            'partner_id': customer.id,
            if (pricelistId != null) 'pricelist_id': pricelistId,
            'order_line': [
              [
                0,
                'virtual_1',
                {'product_id': productId, 'product_uom_qty': qty},
              ],
            ],
          },
          'field_names': ['order_line'],
          'fields_spec': {
            'partner_id': <String, dynamic>{},
            'pricelist_id': <String, dynamic>{},
            'order_line': {
              'fields': {
                'product_id': <String, dynamic>{},
                'product_uom_qty': <String, dynamic>{},
                'price_unit': <String, dynamic>{},
              },
            },
          },
        },
      );
      final value = result is Map && result['value'] is Map ? result['value'] as Map : const {};
      final commands = value['order_line'];
      if (commands is! List) return null;
      for (final command in commands) {
        // [0|1, id, {price_unit: …}] — a new line, or an update of the one sent.
        if (command is List && command.length > 2 && command[2] is Map) {
          final price = (command[2] as Map)['price_unit'];
          if (price is num && price > 0) {
            developer.log('Odoo price of $productId × $qty for ${customer.name}: $price', name: 'odoo');
            return price.toDouble();
          }
        }
      }
      return null;
    } catch (e) {
      developer.log('Odoo price of $productId not read: $e', name: 'odoo');
      return null;
    }
  }

  /// How many products the offline catalogue keeps.
  static const _catalogueSize = 1000;

  @override
  Future<Either<Failure, int>> downloadCustomers() async {
    final first = await _customersFrom('');
    final mine = await _customersFrom('', mine: true);
    // A user with no customers of their own (a manager, admin): everyone's, up to the limit.
    final all = mine.fold((_) => 0, (list) => list.length) == 0 ? await _customersFrom('', everyone: true) : mine;
    await _bookWrites;
    return all.fold<Either<Failure, int>>(
      (failure) => first.fold((f) => Left(f), (list) => Right(list.length)),
      (list) => Right(list.length),
    );
  }

  @override
  Future<Either<Failure, int>> downloadProducts() async =>
      (await _productsFrom('', limit: _catalogueSize)).map((list) => list.length);

  /// Offline, a search the phone hasn't seen yet looks through the customers / products it saved
  /// for the empty search instead.
  /// Offline (or the server out of reach), customers come from the phone's customer book: every
  /// customer seen online, searched by name or code.
  @override
  Future<Either<Failure, List<Customer>>> getCustomers({
    String search = '',
    RegionType? region,
    int offset = 0,
    int limit = 20,
  }) async {
    final result = await _customersFrom(search, region: region, offset: offset, limit: limit);
    if (result.isRight() || result.fold((f) => f is! NetworkFailure, (_) => true)) return result;
    try {
      final all = await _customersOffline(search);
      final offline = all.skip(offset).take(limit).toList();
      developer.log('Customers offline: ${offline.length} of ${all.length} from the phone for "$search"', name: 'odoo');
      return all.isEmpty && search.trim().isEmpty ? result : Right(offline);
    } catch (e) {
      developer.log('Customer book not readable: $e', name: 'odoo');
      return result;
    }
  }

  Future<List<Customer>> _customersOffline(String search) async {
    final book = await _cache?.read(_customerBook);
    final entries = book?.data;
    if (entries is! Map) return const [];
    final q = search.trim().toLowerCase();
    final rows = <Map<String, dynamic>>[];
    final children = <Map<String, dynamic>>[];
    for (final entry in entries.values) {
      if (entry is! Map || entry['row'] is! Map) continue;
      final row = Map<String, dynamic>.from(entry['row'] as Map);
      if (q.isNotEmpty && !'${row['name'] ?? ''} ${row['ref'] ?? ''}'.toLowerCase().contains(q)) continue;
      rows.add(row);
      for (final c in (entry['children'] as List? ?? const [])) {
        if (c is Map) children.add(Map<String, dynamic>.from(c));
      }
    }
    rows.sort((a, b) => '${a['name']}'.toLowerCase().compareTo('${b['name']}'.toLowerCase()));
    return _customersOf(await _customerTypeField(), rows.take(100).toList(), children);
  }

  /// Book writes, one after another (each reads the book, adds to it and writes it back).
  Future<void> _bookWrites = Future.value();

  /// Adds [rows] (and their addresses) to the customer book.
  Future<void> _remember(List<Map<String, dynamic>> rows, List<Map<String, dynamic>> children) =>
      _bookWrites = _bookWrites.then((_) => _addToBook(rows, children));

  Future<void> _addToBook(List<Map<String, dynamic>> rows, List<Map<String, dynamic>> children) async {
    final cache = _cache;
    if (cache == null || rows.isEmpty) return;
    try {
      final saved = (await cache.read(_customerBook))?.data;
      final book = <String, dynamic>{
        if (saved is Map)
          for (final e in saved.entries) '${e.key}': e.value,
      };
      for (final r in rows) {
        book['${r['id']}'] = {
          'row': r,
          'children': [
            for (final c in children)
              if (_id(c['parent_id']) == r['id']) c,
          ],
        };
      }
      while (book.length > _customerBookMax) {
        book.remove(book.keys.first);
      }
      await cache.write(_customerBook, book);
      developer.log('Customer book: ${book.length} customers on the phone', name: 'odoo');
    } catch (e) {
      developer.log('Customer book not saved: $e', name: 'odoo');
    }
  }

  /// res.partner's "Customer Type" field, when it has one.
  Future<String?> _customerTypeField() async {
    final partnerFields = await _fields('res.partner');
    return partnerFields.entries
        .where((e) => '${e.value['string']}'.toLowerCase().replaceAll(' ', '') == 'customertype')
        .map((e) => e.key)
        .firstOrNull;
  }

  /// Offline, products come from the catalogue saved by [downloadProducts] (else the first page
  /// seen online), searched by name or code.
  @override
  Future<Either<Failure, List<Product>>> getProducts({String search = '', int offset = 0, int limit = 20}) async {
    final result = await _productsFrom(search, limit: limit, offset: offset);
    if (result.isRight() || result.fold((f) => f is! NetworkFailure, (_) => true)) return result;
    // Offline: the saved catalogue, searched and paged on the phone.
    final q = search.trim().toLowerCase();
    var saved = await _productsFrom('', limit: _catalogueSize);
    if (saved.isLeft()) saved = await _productsFrom('');
    if (saved.isLeft()) return result;
    return saved.map(
      (all) => [
        for (final p in all)
          if (q.isEmpty || '${p.name} ${p.code}'.toLowerCase().contains(q)) p,
      ].skip(offset).take(limit).toList(),
    );
  }

  /// Customers from the server: [search] by name or code; [mine] for every customer whose
  /// salesperson is the signed-in user (to fill the customer book). Each answer goes in the book.
  Future<Either<Failure, List<Customer>>> _customersFrom(
    String search, {
    bool mine = false,
    bool everyone = false,
    List<int>? ids,
    RegionType? region,
    int offset = 0,
    int? limit,
  }) => _guard('customers', () async {
    final partnerFields = await _fields('res.partner');
    final customerTypeField = await _customerTypeField();
    final query = search.trim();
    final uid = mine ? await _uid() : null;

    final rows = await _odoo.searchRead(
      'res.partner',
      domain: [
        // As the web form's Customer field: customers, companies (no contacts), not deprecated,
        // of the order's region (supplier_type = region_type).
        ['parent_id', '=', false],
        if (partnerFields.containsKey('customer'))
          ['customer', '=', true]
        else if (partnerFields.containsKey('customer_rank'))
          ['customer_rank', '>', 0],
        if (partnerFields.containsKey('deprecated')) ['deprecated', '=', false],
        if (region != null && partnerFields.containsKey('supplier_type')) ['supplier_type', '=', region.name],
        if (ids != null) ['id', 'in', ids] else if (uid != null && uid > 0) ['user_id', '=', uid],
        // Name, code or phone, as the web's search.
        // Name, code (also the code the web shows in front of the name) or phone.
        if (query.isNotEmpty) ...[
          '|',
          '|',
          '|',
          ['name', 'ilike', query],
          ['ref', 'ilike', query],
          ['display_name', 'ilike', query],
          [partnerFields.containsKey('mobile') ? 'mobile' : 'phone', 'ilike', query],
        ],
      ],
      fields: await _existing('res.partner', [
        'name',
        'display_name',
        'ref',
        'customer_code',
        'partner_code',
        'phone',
        'mobile',
        'credit',
        'credit_limit',
        'branch_ids',
        'property_product_pricelist',
        'property_payment_term_id',
        'team_id',
        'street',
        'city',
        'supplier_type',
        ?customerTypeField,
      ]),
      limit: limit ?? (mine || everyone || ids != null ? 2000 : 20),
      offset: offset > 0 ? offset : null,
      order: 'name, id',
    );
    if (rows.isEmpty) return const <Customer>[];

    final children = await _odoo.searchRead(
      'res.partner',
      domain: [
        ['parent_id', 'in', rows.map((r) => r['id']).toList()],
        [
          'type',
          'in',
          ['invoice', 'delivery'],
        ],
      ],
      fields: const ['parent_id', 'type', 'name', 'street', 'city'],
    );
    unawaited(_remember(rows, children));
    return _customersOf(customerTypeField, rows, children);
  });

  /// The customer's code as the web shows it ("ADR-0828-A"): the Reference (`ref`), else a custom
  /// code field, else what the web puts in brackets in front of the name.
  static String _customerCode(Map<String, dynamic> r) {
    for (final f in const ['ref', 'customer_code', 'partner_code', 'code']) {
      if (_str(r[f]).trim().isNotEmpty) return _str(r[f]).trim();
    }
    final shown = RegExp(r'^\s*\[([^\]]+)\]').firstMatch(_str(r['display_name']));
    return shown?.group(1)?.trim() ?? '';
  }

  List<Customer> _customersOf(
    String? customerTypeField,
    List<Map<String, dynamic>> rows,
    List<Map<String, dynamic>> children,
  ) {
    String where(Map<String, dynamic> r) => [_str(r['street']), _str(r['city'])].where((s) => s.isNotEmpty).join(', ');

    return [
      for (final r in rows)
        Customer(
          id: r['id'] as int,
          code: _customerCode(r),
          name: _str(r['name']),
          customerType: switch (customerTypeField == null ? null : r[customerTypeField]) {
            final List<dynamic> m2o => _name(m2o),
            final String value => value,
            _ => 'Customer',
          },
          balance: _num(r['credit']),
          creditLimit: _num(r['credit_limit']),
          phone: _str(r['phone']).isNotEmpty ? _str(r['phone']) : _str(r['mobile']),
          addresses: [
            CustomerAddress(id: r['id'] as int, label: _str(r['name']), address: where(r)),
            for (final c in children)
              if (_id(c['parent_id']) == r['id'])
                CustomerAddress(
                  id: c['id'] as int,
                  label: _str(c['name']).isNotEmpty ? _str(c['name']) : _str(c['type']),
                  address: where(c),
                ),
          ],
          salesChannelId: _id(r['team_id']) ?? 0,
          pricelistId: _id(r['property_product_pricelist']) ?? 0,
          paymentTermId: _id(r['property_payment_term_id']) ?? 0,
          functionalUnitIds: [
            if (r['branch_ids'] is List)
              for (final id in r['branch_ids'] as List)
                if (id is int) id,
          ],
          region: r['supplier_type'] == 'foreign' ? RegionType.foreign : RegionType.local,
        ),
    ];
  }

  Future<Either<Failure, List<Product>>> _productsFrom(String search, {int limit = 80, int offset = 0}) =>
      _guard('products', () async {
        final query = search.trim();
        final rows = await _odoo.searchRead(
          'product.product',
          domain: [
            // As the web form's Product field: saleable, not deprecated.
            ['sale_ok', '=', true],
            if ((await _fields('product.product')).containsKey('is_deprecated')) ['is_deprecated', '=', false],
            if (query.isNotEmpty) ...[
              '|',
              ['name', 'ilike', query],
              ['default_code', 'ilike', query],
            ],
          ],
          fields: await _existing('product.product', const [
            'name',
            'default_code',
            'uom_id',
            'description_sale',
            // Stock: free_qty is on hand less what's reserved; is_storable (Odoo 18+) / type says
            // whether the product is stocked at all.
            'free_qty',
            'qty_available',
            'is_storable',
            'type',
          ]),
          limit: limit,
          offset: offset > 0 ? offset : null,
          order: 'default_code, name',
        );

        // Packings: product.packaging per product, or the line field's own records for everyone.
        final packings = <int, List<PackingUnit>>{};
        final packingField = (await _loadSchema()).line(LineFieldKey.packing);
        final relation = packingField?.relation;
        if (relation != null && rows.isNotEmpty) {
          try {
            if (relation == 'product.packaging') {
              final packs = await _odoo.searchRead(
                relation,
                domain: [
                  ['product_id', 'in', rows.map((r) => r['id']).toList()],
                ],
                fields: const ['name', 'qty', 'product_id'],
              );
              for (final p in packs) {
                (packings[_id(p['product_id'])!] ??= []).add(
                  PackingUnit(id: p['id'] as int, name: _str(p['name']), size: _num(p['qty'])),
                );
              }
            } else {
              final all = await _records(relation);
              for (final r in rows) {
                packings[r['id'] as int] = [for (final o in all) PackingUnit(id: o.id, name: o.name, size: 0)];
              }
            }
          } on OdooException catch (e) {
            developer.log('Packings not readable: $e', name: 'odoo');
          }
        }

        return [
          for (final r in rows)
            Product(
              id: r['id'] as int,
              code: _str(r['default_code']),
              name: _str(r['name']),
              description: _str(r['description_sale']).isNotEmpty ? _str(r['description_sale']) : _str(r['name']),
              uom: _name(r['uom_id']),
              packings: packings[r['id']] ?? const [],
              freeQty: _stockOf(r),
            ),
        ];
      });

  /// The product's free quantity, or null when it isn't a stocked product (a service, a
  /// consumable) or the server doesn't say.
  static double? _stockOf(Map<String, dynamic> r) {
    final stocked = r.containsKey('is_storable') ? r['is_storable'] == true : r['type'] == 'product';
    if (!stocked) return null;
    final free = r['free_qty'] ?? r['qty_available'];
    return free is num ? free.toDouble() : null;
  }

  @override
  Future<Either<Failure, CustomerDues>> getDues(Customer customer) => _guard('customer dues', () async {
    final moves = await _odoo.searchRead(
      'account.move',
      domain: [
        ['move_type', '=', 'out_invoice'],
        ['state', '=', 'posted'],
        [
          'payment_state',
          'in',
          ['not_paid', 'partial'],
        ],
        ['partner_id', 'child_of', customer.id],
      ],
      fields: await _existing('account.move', const [
        'name',
        'invoice_date',
        'invoice_date_due',
        'amount_total',
        'amount_residual',
        'currency_id',
      ]),
      order: 'invoice_date_due asc, id asc',
      limit: 200,
    );
    DateTime? lastDate;
    double? lastAmount;
    try {
      final payments = await _odoo.searchRead(
        'account.payment',
        domain: [
          ['partner_id', 'child_of', customer.id],
          ['payment_type', '=', 'inbound'],
          [
            'state',
            'not in',
            ['draft', 'cancel', 'canceled', 'rejected'],
          ],
        ],
        fields: const ['date', 'amount'],
        order: 'date desc, id desc',
        limit: 1,
      );
      if (payments.isNotEmpty) {
        lastDate = _date(payments.first['date']);
        lastAmount = _num(payments.first['amount']);
      }
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
      developer.log('Last payment of ${customer.name} not readable: $e', name: 'odoo');
    }
    developer.log('Dues of ${customer.name}: ${moves.length} unpaid invoice(s)', name: 'odoo');
    return CustomerDues(
      invoices: [
        for (final m in moves)
          DueInvoice(
            id: m['id'] as int,
            number: _str(m['name']),
            date: _date(m['invoice_date']),
            dueDate: _date(m['invoice_date_due']),
            total: _num(m['amount_total']),
            due: _num(m['amount_residual']),
            currency: _name(m['currency_id']).isEmpty ? 'BDT' : _name(m['currency_id']),
          ),
      ],
      lastPaymentDate: lastDate,
      lastPaymentAmount: lastAmount,
    );
  });

  // --- Saving ---------------------------------------------------------------------------------

  /// The order's values as Odoo's create / write takes them: header and lines.
  Future<Map<String, dynamic>> _orderValues(OrderHeader header, List<OrderLineDraft> kept) async {
    final schema = await _loadSchema();
    final uid = await _uid();
    return <String, dynamic>{
      'partner_id': header.customer.id,
      if (header.invoiceAddress case final a? when schema.hasOrder('partner_invoice_id')) 'partner_invoice_id': a.id,
      if (header.deliveryAddress case final a? when schema.hasOrder('partner_shipping_id')) 'partner_shipping_id': a.id,
      if (header.pricelist case final p?) 'pricelist_id': p.id,
      if (header.paymentTerm case final t? when schema.hasOrder('payment_term_id')) 'payment_term_id': t.id,
      if (schema.hasOrder('validity_date')) 'validity_date': _day(header.expiration),
      if (uid != null && uid > 0 && schema.hasOrder('user_id')) 'user_id': uid,
      if (header.note.isNotEmpty && schema.hasOrder('note')) 'note': header.note,
      if (header.pi case final pi? when schema.hasOrder('pi_id')) 'pi_id': pi.id,
      ..._customOrderValues(schema, header),
      'order_line': [
        for (final line in kept)
          [
            0,
            0,
            {
              'product_id': line.product.id,
              'product_uom_qty': line.qty,
              'price_unit': line.unitPrice,
              ..._customLineValues(schema, line),
            },
          ],
      ],
    };
  }

  @override
  Future<Either<Failure, SalesOrder>> update({
    required int id,
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required bool submit,
    List<OrderAttachment> attachments = const [],
  }) => _guard('update', () async {
    final kept = lines.where((line) => line.qty > 0).toList();
    if (kept.isEmpty) throw const OdooException(status: 422, message: 'Add at least one product');
    final schema = await _loadSchema();
    final values = await _orderValues(header, kept);
    // The lines are written anew (as the web's form saves them); free lines come back from the
    // offers below.
    values['order_line'] = [
      [5, 0, 0],
      ...(values['order_line'] as List),
    ];
    values.remove('user_id');
    await _fillFromChannel(schema, values);
    await _odoo.call('sale.order', 'write', ids: [id], params: {'vals': values});
    developer.log('Order $id updated (${kept.length} lines)', name: 'odoo');
    await _attach(id, attachments);
    await _freeLines(id);
    if (submit) await _submit(id);
    return (await _orderDetail(id)).order;
  });

  @override
  Future<Either<Failure, SalesOrder>> save({
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required bool submit,
    List<OrderAttachment> attachments = const [],
  }) => _guard('save', () async {
    final kept = lines.where((line) => line.qty > 0).toList();
    if (kept.isEmpty) throw const OdooException(status: 422, message: 'Add at least one product');

    final values = await _orderValues(header, kept);

    // Online: straight to Odoo. Offline (or the server out of reach): kept on the phone. Both
    // carry the same tag, so an answer lost on the way can't end in two orders.
    final localId = LocalId.create();
    if (_queue == null || await _network?.isOnline() != false) {
      try {
        final id = await _pushOrder(
          values,
          submit: submit,
          tag: 'APP-$localId',
          queued: false,
          attachments: attachments,
        );
        return (await _orderDetail(id)).order;
      } on OdooException catch (e) {
        if (_queue == null || !OdooClient.isUnreachable(e)) rethrow;
      }
    }
    return _keepOnPhone(localId, header, kept, values, submit: submit, attachments: attachments);
  });

  /// Puts the order in the sync queue and answers with its "Saved on phone" row. What the list
  /// shows for it travels in the body's `display`.
  Future<SalesOrder> _keepOnPhone(
    String localId,
    OrderHeader header,
    List<OrderLineDraft> lines,
    Map<String, dynamic> values, {
    required bool submit,
    List<OrderAttachment> attachments = const [],
  }) async {
    final now = DateTime.now();
    // The files move into the app's own folder: a picked photo's temporary copy may be gone by the
    // time the order is sent.
    final kept = <OrderAttachment>[];
    if (attachments.isNotEmpty) {
      final folder = Directory('${(await getApplicationDocumentsDirectory()).path}/pending_attachments/$localId');
      await folder.create(recursive: true);
      for (final a in attachments) {
        final file = File(a.path);
        if (!file.existsSync()) continue;
        final copy = await file.copy('${folder.path}/${a.name.replaceAll(RegExp(r'[/\\]'), '_')}');
        kept.add(OrderAttachment(path: copy.path, name: a.name, size: a.size));
      }
    }
    final total = lines.fold(0.0, (sum, line) => sum + line.qty * line.unitPrice);
    final display = {
      'customerCode': header.customer.code,
      'customerName': header.customer.name,
      'date': now.toIso8601String(),
      'typeName': header.type?.name ?? '',
      'lineCount': lines.length,
      'totalQty': lines.fold(0.0, (sum, line) => sum + line.qty),
      'total': total,
      'currency': header.type == null ? 'BDT' : currencyOfType(header.type!.name),
    };
    await _queue!.add(
      SyncRequest.create(
        entity: syncEntity,
        endpoint: syncEndpoint,
        body: {
          'values': values,
          'submit': submit,
          'tag': 'APP-$localId',
          'display': display,
          if (kept.isNotEmpty) 'attachments': [for (final a in kept) a.toJson()],
        },
        localId: localId,
        label: header.customer.name,
      ),
    );
    _engine?.schedule();
    developer.log('Order for ${header.customer.name} kept on the phone ($localId)', name: 'odoo');
    return _phoneOrder(-now.millisecondsSinceEpoch ~/ 1000, display);
  }

  static SalesOrder _phoneOrder(int id, Map<dynamic, dynamic> d) => SalesOrder(
    id: id,
    number: '—',
    customerCode: '${d['customerCode'] ?? ''}',
    customerName: '${d['customerName'] ?? ''}',
    date: DateTime.tryParse('${d['date']}') ?? DateTime.now(),
    status: SalesOrderStatus.draft,
    typeName: '${d['typeName'] ?? ''}',
    lineCount: (d['lineCount'] as num?)?.toInt() ?? 0,
    totalQty: (d['totalQty'] as num?)?.toDouble() ?? 0,
    total: (d['total'] as num?)?.toDouble() ?? 0,
    currency: '${d['currency'] ?? 'BDT'}',
    savedOnPhone: true,
  );

  /// Orders still waiting in the sync queue, newest first, as "Saved on phone" rows.
  Future<List<SalesOrder>> _ordersOnPhone() async {
    final queue = _queue;
    if (queue == null) return const [];
    final tasks = await queue.watchEntity(syncEntity).first;
    return [
      for (final task in tasks.reversed)
        if (task.body case final String json)
          if (jsonDecode(json) case {'display': final Map<dynamic, dynamic> display}) _phoneOrder(-task.id, display),
    ];
  }

  /// Creates the order on Odoo (after the server-side fills: functional unit, sales process…) and
  /// submits it when asked. [tag] goes in the order's `origin`, so a send repeated after a lost
  /// answer, or after the app was closed half-way, finds the order instead of making a second one.
  /// A [queued] order whose submit is refused stays a draft (the user submits it later); a direct
  /// one reports the refusal.
  Future<int> _pushOrder(
    Map<String, dynamic> values, {
    required bool submit,
    required String tag,
    bool queued = true,
    List<OrderAttachment> attachments = const [],
  }) async {
    final schema = await _loadSchema();
    final order = Map<String, dynamic>.from(values);
    if (schema.hasOrder('origin')) {
      final known = await _odoo.searchRead(
        'sale.order',
        domain: [
          ['origin', '=', tag],
        ],
        fields: const ['id'],
        limit: 1,
      );
      if (known.isNotEmpty) return known.first['id'] as int;
      order['origin'] = tag;
    }
    await _fillFromChannel(schema, order);
    await _logMissing(schema, order);
    final id = await _odoo.create('sale.order', order);
    // Files first: a process that requires documents checks them on submit.
    await _attach(id, attachments);
    await _freeLines(id);
    if (submit) {
      try {
        await _submit(id);
      } on OdooException catch (e) {
        // From the queue the order itself is in: it stays a draft for the user to submit.
        if (!queued) rethrow;
        developer.log('Queued order $id saved; submit refused: $e', name: 'odoo');
      }
    }
    return id;
  }

  /// Puts [files] on order [id] as attachments (`ir.attachment`, shown in the order's chatter and
  /// counted by Odoo's "Document Required").
  Future<void> _attach(int id, List<OrderAttachment> files) async {
    for (final a in files) {
      final file = File(a.path);
      if (!file.existsSync()) {
        developer.log('Attachment ${a.name} is gone from the phone; skipped', name: 'odoo');
        continue;
      }
      await _odoo.create('ir.attachment', {
        'name': a.name,
        'datas': base64Encode(await file.readAsBytes()),
        'res_model': 'sale.order',
        'res_id': id,
      });
    }
    if (files.isNotEmpty) developer.log('${files.length} file(s) attached to sale.order $id', name: 'odoo');
  }

  /// The sync engine's handler for [syncEndpoint]: sends one order kept on the phone.
  Future<SyncOutcome> pushQueued(Object? body, String operationId) async {
    if (body is! Map || body['values'] is! Map) return const SyncRejected('syncRejected');
    try {
      final files = [
        for (final a in (body['attachments'] as List? ?? const []))
          if (a is Map) OrderAttachment.fromJson(a),
      ];
      final id = await _pushOrder(
        Map<String, dynamic>.from(body['values'] as Map),
        submit: body['submit'] == true,
        tag: '${body['tag'] ?? 'APP-$operationId'}',
        attachments: files,
      );
      developer.log('Queued order sent: sale.order $id', name: 'odoo');
      // Sent: the phone's copies of its files can go.
      for (final a in files) {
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
      if (e.status == 0 || e.status >= 500)
        return SyncRetryLater(e.message.isEmpty ? 'dioInternalServerError' : e.message);
      return SyncRejected(e.message.isEmpty ? 'syncRejected' : e.message);
    }
  }

  Map<String, dynamic> _customOrderValues(SaleOrderSchema schema, OrderHeader h) {
    final values = <String, dynamic>{};
    void put(OrderFieldKey key, Object? value) {
      final field = schema.order(key);
      if (field != null && value != null) values[field.name] = value;
    }

    put(OrderFieldKey.salesChannel, _writeValue(OrderFieldKey.salesChannel, h.salesChannel));
    if (h.type case final type?) {
      put(OrderFieldKey.type, _writeValue(OrderFieldKey.type, OrderOption(id: type.id, name: type.name)));
    }
    put(OrderFieldKey.deliveryMode, _writeValue(OrderFieldKey.deliveryMode, h.deliveryMode));
    put(OrderFieldKey.operatingUnit, _writeValue(OrderFieldKey.operatingUnit, h.operatingUnit));
    if (schema.order(OrderFieldKey.vat) case final f? when h.vat != null) {
      put(OrderFieldKey.vat, _twoWay(f, positive: h.vat == VatType.vat, word: 'vat'));
    }
    if (schema.order(OrderFieldKey.bond) case final f? when h.bond != null) {
      put(OrderFieldKey.bond, _twoWay(f, positive: h.bond == BondType.bonded, word: 'bond'));
    }
    if (schema.order(OrderFieldKey.region) case final f? when f.isSelection) {
      final word = h.region == RegionType.local ? 'local' : 'foreign';
      put(
        OrderFieldKey.region,
        f.selection.where((s) => '${s.$1} ${s.$2}'.toLowerCase().contains(word)).firstOrNull?.$1,
      );
    }
    put(OrderFieldKey.demo, schema.order(OrderFieldKey.demo) == null ? null : h.demo);
    if (h.poReference.isNotEmpty) put(OrderFieldKey.poReference, h.poReference);
    if (h.poDate case final date?) put(OrderFieldKey.poDate, _day(date));
    // Sales Type follows the order type: "L/C(USD-Local)" → L/C sales, "Cash(BDT-Local)" → cash.
    if (schema.order(OrderFieldKey.salesType) case final f? when h.type != null) {
      final type = h.type!.name.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
      final word = type.startsWith('lc')
          ? 'lc'
          : type.startsWith('tt')
          ? 'tt'
          : type.contains('contract')
          ? 'contract'
          : type.contains('credit')
          ? 'credit'
          : type.contains('cash')
          ? 'cash'
          : null;
      if (word != null) {
        put(
          OrderFieldKey.salesType,
          f.selection.where((s) => '${s.$1} ${s.$2}'.toLowerCase().replaceAll('/', '').contains(word)).firstOrNull?.$1,
        );
      }
    }
    return values;
  }

  Map<String, dynamic> _customLineValues(SaleOrderSchema schema, OrderLineDraft line) {
    final values = <String, dynamic>{};
    void put(LineFieldKey key, Object? value) {
      final field = schema.line(key);
      if (field != null && value != null) values[field.name] = value;
    }

    if (line.packing case final packing?) put(LineFieldKey.packing, packing.id);
    if (line.commissionPercent > 0) put(LineFieldKey.commissionPercent, line.commissionPercent);
    if (line.commissionUnit > 0) put(LineFieldKey.commissionUnit, line.commissionUnit);
    if (line.discAmount > 0) put(LineFieldKey.discAmount, line.discAmount);
    // Final Disc. is readonly on the web (Odoo works it out, or its Final Discount wizard sets it).
    return values;
  }

  /// Odoo finds an order's sales process by functional unit + customer type + region type, and
  /// refuses the order when they don't match a configured `sale.order.channel`. The channel the
  /// user picked holds exactly that combination, so the order takes those values from it (and its
  /// operating unit when the user chose none).
  Future<void> _fillFromChannel(SaleOrderSchema schema, Map<String, dynamic> values) async {
    final channelField = schema.order(OrderFieldKey.salesChannel);
    final channelId = channelField == null ? null : _id(values[channelField.name]);
    final relation = channelField?.relation;
    if (channelId == null || relation == null) return;

    final wanted = await _existing(relation, const [
      'functional_unit',
      'customer_type',
      'region_type',
      'operating_unit_id',
      'warehouse_id',
    ]);
    if (wanted.isEmpty) return;
    final rows = await _odoo.read(relation, [channelId], fields: wanted);
    if (rows.isEmpty) return;
    final channel = rows.first;

    if (schema.order(OrderFieldKey.functionalUnit) case final f? when _id(channel['functional_unit']) != null) {
      values[f.name] = _id(channel['functional_unit']);
    }
    if (schema.order(OrderFieldKey.region) case final f?
        when f.isSelection && _str(channel['region_type']).isNotEmpty) {
      final region = _str(channel['region_type']);
      if (f.selection.any((s) => s.$1 == region)) values[f.name] = region;
    }
    if (schema.order(OrderFieldKey.operatingUnit) case final f? when _id(channel['operating_unit_id']) != null) {
      values.putIfAbsent(f.name, () => _id(channel['operating_unit_id']));
    }
    if (schema.order(OrderFieldKey.warehouse) case final f? when _id(channel['warehouse_id']) != null) {
      values.putIfAbsent(f.name, () => _id(channel['warehouse_id']));
    }
    if (schema.order(OrderFieldKey.customerType) case final f? when _id(channel['customer_type']) != null) {
      if (f.isMany2one) {
        values[f.name] = _id(channel['customer_type']);
      } else if (f.isSelection) {
        final name = _norm(_name(channel['customer_type']));
        final hit = f.selection.where((s) => _norm(s.$1) == name || _norm(s.$2) == name).firstOrNull;
        if (hit != null) values[f.name] = hit.$1;
      }
    }
    final branchId = _id(values[schema.order(OrderFieldKey.functionalUnit)?.name ?? '']);
    if (schema.hasOrder('sale_process_config_id') && branchId != null) {
      values['sale_process_config_id'] = await _processConfig(
        branchId: branchId,
        customerTypeId: _id(channel['customer_type']),
        customerTypeName: _name(channel['customer_type']),
      );
    }
    developer.log(
      'From sales channel $channelId: ${{
        for (final k in ['branch_id', 'region_type', 'customer_type', 'operating_unit_id', 'warehouse_id', 'credit_sales_or_lc', 'sale_process_config_id']) k: values[k],
      }}',
      name: 'odoo',
    );
  }

  static String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  /// The Sales Process (`sale.process.config`) for a functional unit and customer type — Odoo
  /// refuses an order without one ("Sales process not configured with company, functional unit and
  /// customer type combination"). Throws that, in plain words, when the server has none.
  Future<int> _processConfig({required int branchId, int? customerTypeId, String customerTypeName = ''}) async {
    const model = 'sale.process.config';
    final rows = await _odoo.searchRead(
      model,
      domain: [
        ['branch_id', '=', branchId],
        if (customerTypeId != null)
          ['customer_type_id', '=', customerTypeId]
        else if (customerTypeName.isNotEmpty)
          ['customer_type_id.name', '=ilike', customerTypeName],
      ],
      fields: const ['name', 'state'],
      order: 'id',
    );
    final config = rows.where((r) => r['state'] == 'done').firstOrNull ?? rows.firstOrNull;
    if (config == null) {
      final branchRows = await _odoo.read('res.branch', [branchId], fields: const ['name']);
      final branch = branchRows.isEmpty ? '' : _str(branchRows.first['name']);
      throw OdooException(
        status: 422,
        message:
            'No Sales Process is configured in Odoo for ${branch.isEmpty ? 'this functional unit' : branch}'
            '${customerTypeName.isEmpty ? '' : ' + $customerTypeName'}. '
            'Ask the Odoo admin to add it (Sales Process Configuration), or pick another sales channel.',
      );
    }
    return config['id'] as int;
  }

  /// A draft made before (or on the web) may lack its Sales Process: set it from the order's own
  /// functional unit and customer type, so submitting doesn't fail on it.
  Future<void> _ensureProcessConfig(SaleOrderSchema schema, int id) async {
    if (!schema.hasOrder('sale_process_config_id')) return;
    final typeField = schema.order(OrderFieldKey.customerType);
    final branchField = schema.order(OrderFieldKey.functionalUnit);
    final row = (await _odoo.read(
      'sale.order',
      [id],
      fields: ['sale_process_config_id', ?branchField?.name, ?typeField?.name],
    )).firstOrNull;
    if (row == null || _id(row['sale_process_config_id']) != null) return;
    final branchId = branchField == null ? null : _id(row[branchField.name]);
    if (branchId == null) return;

    final typeValue = typeField == null ? null : row[typeField.name];
    final typeName = switch (typeValue) {
      [_, final String name, ...] => name,
      final String value => typeField!.selection.where((s) => s.$1 == value).map((s) => s.$2).firstOrNull ?? value,
      _ => '',
    };
    final config = await _processConfig(
      branchId: branchId,
      customerTypeId: typeValue is List ? _id(typeValue) : null,
      customerTypeName: typeName,
    );
    await _odoo.call(
      'sale.order',
      'write',
      ids: [id],
      params: {
        'vals': {'sale_process_config_id': config},
      },
    );
  }

  /// Logs the required fields the order still lacks, so a refusal is easy to trace.
  Future<void> _logMissing(SaleOrderSchema schema, Map<String, dynamic> values) async {
    try {
      final names = schema.orderFields.values.where((f) => f.required).map((f) => f.name).toList();
      final defaults = await _odoo.call('sale.order', 'default_get', params: {'fields': names});
      final missing = schema.missingRequired(values, defaults is Map ? Map<String, dynamic>.from(defaults) : const {});
      if (missing.isNotEmpty) {
        developer.log(
          'sale.order still needs: ${missing.map((f) => '${f.label} (${f.name})').join(', ')}',
          name: 'odoo',
        );
      }
    } on OdooException catch (e) {
      developer.log('default_get failed: $e', name: 'odoo');
    }
  }

  /// Sends a draft for approval with the form's own button: one whose label speaks of approval or
  /// submitting (found in the order's form view), else `action_confirm`. When the button opens a
  /// wizard instead (confirmation, credit limit crossed…), the wizard is filled from the action's
  /// context and its own confirm button is pressed.
  Future<void> _submit(int id) async {
    await _ensureProcessConfig(await _loadSchema(), id);
    final method = await _submitMethodFor(id);
    developer.log('Submit sale.order $id → $method', name: 'odoo');
    final result = await _odoo.call('sale.order', method, ids: [id]);
    await _runWizard(result, depth: 0);
  }

  /// [cancelling]: the wizard confirms a cancellation (its "Cancel …" button is the one to press,
  /// and a reason field, when it has one, gets [reason]).
  Future<void> _runWizard(
    dynamic action, {
    required int depth,
    bool cancelling = false,
    bool rejecting = false,
    String reason = '',
  }) async {
    if (depth > 2 || action is! Map || action['type'] != 'ir.actions.act_window') return;
    final model = '${action['res_model'] ?? ''}';
    if (model.isEmpty || model == 'sale.order') return;
    final context = action['context'] is Map
        ? Map<String, dynamic>.from(action['context'] as Map)
        : <String, dynamic>{};
    developer.log('${cancelling ? 'Cancel' : 'Submit'} opened wizard $model', name: 'odoo');

    // A reason / note field on the wizard gets the user's reason.
    final values = <String, dynamic>{};
    if (cancelling || rejecting || reason.isNotEmpty) {
      try {
        final fields = await _fields(model);
        for (final name in const ['cancel_reason', 'reject_reason', 'reason', 'note', 'comment']) {
          if (fields.containsKey(name)) {
            values[name] = reason;
            break;
          }
        }
      } on OdooException {
        // No fields to read: create it bare.
      }
    }

    final existing = _id(action['res_id']);
    final wizardId = existing != null && existing > 0
        ? existing
        : (await _odoo.call(
                        model,
                        'create',
                        params: {
                          'vals_list': [values],
                        },
                        context: context,
                      )
                      as List)
                  .first
              as int;
    final button = await _findSubmitMethod(model, fallback: '', cancelling: cancelling, rejecting: rejecting);
    if (button.isEmpty) {
      throw OdooException(
        status: 422,
        message: 'Odoo asks for a confirmation ($model). Open the order on the web to finish.',
      );
    }
    final next = await _odoo.call(model, button, ids: [wizardId], context: context);
    await _runWizard(next, depth: depth + 1, cancelling: cancelling, rejecting: rejecting, reason: reason);
  }

  /// Whether a form button with `invisible="[rule]"` shows for an order in [state], as the web
  /// works it out for the simple rules the order form uses (`state != 'x'`, `state not in [...]`,
  /// `state in [...]`, joined by `or`). A part it can't read doesn't hide the button.
  static bool _shownIn(String rule, String state) {
    final r = rule.trim();
    if (r.isEmpty || r == '0' || r == 'False') return true;
    if (r == '1' || r == 'True') return false;
    bool hides(String part) {
      final p = part.trim().replaceAll('"', "'");
      List<String> values(String s) => [for (final m in RegExp(r"'([^']*)'").allMatches(s)) m.group(1)!];
      if (RegExp(r"^state\s*!=\s*'").hasMatch(p)) return values(p).first != state;
      if (RegExp(r"^state\s*==\s*'").hasMatch(p)) return values(p).first == state;
      if (RegExp(r'^state\s+not\s+in\b').hasMatch(p)) return !values(p).contains(state);
      if (RegExp(r'^state\s+in\b').hasMatch(p)) return values(p).contains(state);
      return false;
    }

    return !r.split(RegExp(r'\s+or\s+')).any(hides);
  }

  /// The order form's object buttons shown for [state]: (method, label).
  Future<List<(String, String)>> _buttonsShownIn(String state) async {
    final result = await _odoo.call(
      'sale.order',
      'get_views',
      params: {
        'views': [
          [false, 'form'],
        ],
      },
    );
    final arch = '${(result as Map)['views']?['form']?['arch'] ?? ''}';
    return [
      for (final tag in RegExp(r'<button\b[^>]*>').allMatches(arch).map((m) => m.group(0)!))
        if (RegExp(r'type="object"').hasMatch(tag) &&
            _shownIn(RegExp(r'invisible="([^"]*)"').firstMatch(tag)?.group(1) ?? '', state))
          (
            RegExp(r'name="([^"]+)"').firstMatch(tag)?.group(1) ?? '',
            (RegExp(r'string="([^"]+)"').firstMatch(tag)?.group(1) ?? '').toLowerCase(),
          ),
    ];
  }

  /// [model]'s form buttons that call a method, as (method, label, css class).
  Future<List<(String, String, String)>> _formButtons(String model) async {
    final result = await _odoo.call(
      model,
      'get_views',
      params: {
        'views': [
          [false, 'form'],
        ],
      },
    );
    final arch = '${(result as Map)['views']?['form']?['arch'] ?? ''}';
    return [
      for (final tag in RegExp(r'<button\b[^>]*>').allMatches(arch).map((m) => m.group(0)!))
        if (RegExp(r'type="object"').hasMatch(tag))
          (
            RegExp(r'name="([^"]+)"').firstMatch(tag)?.group(1) ?? '',
            (RegExp(r'string="([^"]+)"').firstMatch(tag)?.group(1) ?? '').toLowerCase(),
            RegExp(r'class="([^"]+)"').firstMatch(tag)?.group(1) ?? '',
          ),
    ];
  }

  /// The server's submit methods (seen on its /doc page), most specific first: retail orders go
  /// through the zone's retail submit, others through the zone's sale-order submit, then the
  /// approval module's own. Only those the order form really shows count, when it can be read.
  Future<String> _submitMethodFor(int id) async {
    final shown = _formMethods ??= await () async {
      try {
        return {for (final b in await _formButtons('sale.order')) b.$1};
      } on OdooException {
        return <String>{};
      }
    }();

    final retail = await _isRetail(id);
    final preferred = [
      if (retail) 'action_retail_submit',
      'action_sale_order_submit',
      'action_to_submit',
      'action_submit',
    ];
    for (final method in preferred) {
      if (shown.isEmpty || shown.contains(method)) return method;
    }
    return _submitMethod ??= await _findSubmitMethod('sale.order', fallback: 'action_confirm');
  }

  Set<String>? _formMethods;

  /// Whether order [id] is a retail order (its customer type), which picks the retail submit.
  Future<bool> _isRetail(int id) async {
    final schema = await _loadSchema();
    final f = schema.order(OrderFieldKey.customerType);
    if (f == null) return false;
    final row = (await _odoo.read('sale.order', [id], fields: [f.name])).firstOrNull;
    final value = row?[f.name];
    return '${value is List ? _name(value) : value}'.toLowerCase().contains('retail');
  }

  Future<String> _findSubmitMethod(
    String model, {
    required String fallback,
    bool cancelling = false,
    bool rejecting = false,
  }) async {
    try {
      final buttons = await _formButtons(model);
      // Confirming a cancellation, "Cancel order" is the button; otherwise it is the one to avoid.
      final avoid = rejecting
          ? RegExp(r'discard|close|back')
          : cancelling
          ? RegExp(r'reject|refuse|back|reset|discard|close')
          : RegExp(r'cancel|reject|refuse|back|reset|discard|close');
      bool unwanted((String, String, String) b) => b.$1.isEmpty || avoid.hasMatch('${b.$1} ${b.$2}');
      final patterns = [
        if (rejecting) RegExp(r'reject|refuse|confirm|yes|ok|proceed|apply|submit|save'),
        if (cancelling) RegExp(r'cancel|confirm|yes|ok|proceed|apply'),
        if (!cancelling && !rejecting) RegExp(r'submit|send.*approv'),
        if (!cancelling && !rejecting) RegExp(r'approv'),
        if (model != 'sale.order' && !cancelling && !rejecting) RegExp(r'confirm|proceed|continue|yes|ok|apply|save'),
      ];
      for (final pattern in patterns) {
        final hit = buttons.where((b) => !unwanted(b) && pattern.hasMatch(b.$2)).firstOrNull;
        if (hit != null) {
          developer.log('Submit → $model.${hit.$1} ("${hit.$2}")', name: 'odoo');
          return hit.$1;
        }
      }
      if (model != 'sale.order') {
        final primary = buttons.where((b) => !unwanted(b) && b.$3.contains('btn-primary')).firstOrNull;
        if (primary != null) return primary.$1;
      }
    } on OdooException catch (e) {
      developer.log('Form view of $model not readable: $e', name: 'odoo');
    }
    return fallback;
  }

  /// The order's approval logs (`so.approval.log.line`) as its history, oldest first. Its fields
  /// are found by type: when it happened, who did it, and what it says.
  Future<List<SalesOrderEvent>> _approvalEvents(SaleOrderSchema schema, dynamic ids) async {
    final logIds = [
      if (ids is List)
        for (final id in ids)
          if (id is int) id,
    ];
    if (logIds.isEmpty) return const [];
    try {
      const model = 'so.approval.log.line';
      final fields = await _fields(model);
      String? pick(bool Function(String name, Map<String, dynamic> f) test, List<String> prefer) {
        for (final name in prefer) {
          final f = fields[name];
          if (f != null && test(name, f)) return name;
        }
        for (final e in fields.entries) {
          if (test(e.key, e.value)) return e.key;
        }
        return null;
      }

      const skip = {'write_date', 'write_uid', '__last_update'};
      final dateField =
          pick(
            (n, f) => !skip.contains(n) && n != 'create_date' && (f['type'] == 'datetime' || f['type'] == 'date'),
            const ['date', 'approval_date', 'action_date', 'approved_date'],
          ) ??
          'create_date';
      final userField =
          pick(
            (n, f) => !skip.contains(n) && n != 'create_uid' && f['type'] == 'many2one' && f['relation'] == 'res.users',
            const ['user_id', 'approver_id', 'approved_by', 'action_by'],
          ) ??
          'create_uid';
      final labelField = pick(
        (n, f) => !skip.contains(n) && n != 'display_name' && (f['type'] == 'selection' || f['type'] == 'char'),
        const ['state', 'stage', 'status', 'approval_name', 'action', 'name'],
      );
      final noteField = pick(
        (n, f) =>
            n != labelField &&
            (f['type'] == 'text' || f['type'] == 'html' || f['type'] == 'char') &&
            RegExp(r'note|remark|comment|reason|message').hasMatch(n),
        const ['note', 'remarks', 'comment', 'reason'],
      );

      final rows = await _odoo.read(
        model,
        logIds,
        fields: [dateField, userField, ?labelField, ?noteField].where(fields.containsKey).toList(),
      );
      String labelOf(Map<String, dynamic> r) {
        final value = labelField == null ? null : r[labelField];
        if (labelField != null &&
            fields[labelField]?['type'] == 'selection' &&
            fields[labelField]?['selection'] is List) {
          for (final pair in fields[labelField]!['selection'] as List) {
            if (pair is List && pair.length >= 2 && pair[0] == value) return '${pair[1]}';
          }
        }
        return value is String ? value : '';
      }

      final events = [
        for (final r in rows)
          if (_date(r[dateField]) case final at?)
            SalesOrderEvent(
              status: _statusOfText(schema, labelOf(r)),
              at: at,
              by: _name(r[userField]),
              note: [labelOf(r), if (noteField != null) _plain(r[noteField])].where((t) => t.isNotEmpty).join(' — '),
            ),
      ]..sort((a, b) => a.at.compareTo(b.at));
      return events;
    } catch (e) {
      // The history is a bonus: the order still opens without it.
      developer.log('Approval logs not readable: $e', name: 'odoo');
      return const [];
    }
  }

  /// (paid, due) over the order's posted customer invoices (credit notes taken off), from what is
  /// left to pay on each (`amount_residual`); null when it has none or they can't be read.
  Future<(double, double)?> _payment(dynamic ids) async {
    final invoiceIds = [
      if (ids is List)
        for (final id in ids)
          if (id is int) id,
    ];
    if (invoiceIds.isEmpty) return null;
    try {
      final rows = await _odoo.read(
        'account.move',
        invoiceIds,
        fields: const ['state', 'move_type', 'amount_total', 'amount_residual'],
      );
      var paid = 0.0;
      var due = 0.0;
      var any = false;
      for (final r in rows) {
        if (r['state'] != 'posted') continue;
        final sign = r['move_type'] == 'out_refund' ? -1 : 1;
        final total = _num(r['amount_total']);
        final left = _num(r['amount_residual']);
        paid += sign * (total - left);
        due += sign * left;
        any = true;
      }
      return any ? (paid, due) : null;
    } catch (e) {
      developer.log('Invoices of the order not readable: $e', name: 'odoo');
      return null;
    }
  }

  /// A status from a log's words: "Zonal Approved", "Submitted", "Cancelled"…
  SalesOrderStatus _statusOfText(SaleOrderSchema schema, String text) {
    final t = text.toLowerCase();
    for (final (value, label) in schema.states) {
      if (value.toLowerCase() == t || label.toLowerCase() == t) return _status(schema, value);
    }
    if (t.contains('cancel') || t.contains('reject')) return SalesOrderStatus.cancelled;
    if (t.contains('zonal') || t.contains('zone')) return SalesOrderStatus.zonalApproval;
    if (t.contains('draft') || t.contains('reset')) return SalesOrderStatus.draft;
    if (t.contains('submit') || t.contains('waiting') || t.contains('to approve'))
      return SalesOrderStatus.salesApproval;
    return SalesOrderStatus.approved;
  }

  // --- Orders ---------------------------------------------------------------------------------

  SalesOrderStatus _status(SaleOrderSchema schema, dynamic state) {
    final value = _str(state).toLowerCase();
    final label = (schema.states.where((s) => s.$1 == state).map((s) => s.$2).firstOrNull ?? value).toLowerCase();
    if (value.contains('cancel') || label.contains('cancel')) return SalesOrderStatus.cancelled;
    if (label.contains('zonal') || value.contains('zonal')) return SalesOrderStatus.zonalApproval;
    if (label.contains('approv') && !label.contains('approved')) return SalesOrderStatus.salesApproval;
    if (value == 'draft' || value == 'sent' || label.contains('draft') || label.contains('quotation')) {
      return SalesOrderStatus.draft;
    }
    return SalesOrderStatus.approved;
  }

  List<AcceptanceCause> _causes(SaleOrderSchema schema, Map<String, dynamic> row) {
    final field = schema.order(OrderFieldKey.acceptanceNote);
    if (field == null) return const [];
    return [
      for (final line in _plain(row[field.name]).split('\n').map((s) => s.trim()))
        if (line.isNotEmpty && !line.toLowerCase().startsWith('acceptance needs')) ServerAcceptanceNote(line),
    ];
  }

  SalesOrder _orderFrom(SaleOrderSchema schema, Map<String, dynamic> row, {int? causes}) {
    final (code, name) = _codeAndName(_name(row['partner_id']));
    final typeField = schema.order(OrderFieldKey.type);
    return SalesOrder(
      id: row['id'] as int,
      number: _str(row['name']),
      customerCode: code,
      customerName: name,
      date: _date(row['date_order']) ?? DateTime.now(),
      status: _status(schema, row['state']),
      typeName: typeField == null ? '' : _optionName(typeField, row[typeField.name]),
      lineCount: row['order_line'] is List ? (row['order_line'] as List).length : 0,
      total: _num(row['amount_total']),
      causeCount: causes ?? _causes(schema, row).length,
      currency: _currency(row, typeField),
      approvedAt: _date(row[schema.order(OrderFieldKey.approvalDate)?.name ?? '']),
      createdAt: _date(row['create_date']),
      updatedAt: _date(row['write_date']),
      deliveryAuth: _deliveryAuth(schema, row),
      invoiceStatus: switch (row['invoice_status']) {
        'invoiced' => SalesInvoiceStatus.invoiced,
        'to invoice' || 'upselling' => SalesInvoiceStatus.toInvoice,
        _ => SalesInvoiceStatus.nothingToInvoice,
      },
      salespersonId: row['user_id'] is List && (row['user_id'] as List).isNotEmpty
          ? (row['user_id'] as List).first as int?
          : null,
      salespersonName: _name(row['user_id']),
    );
  }

  /// The order's currency: its own `currency_id` (USD / BDT), else what the type's name says.
  String _currency(Map<String, dynamic> row, OdooField? typeField) {
    final currency = _name(row['currency_id']).toUpperCase();
    if (currency.isNotEmpty) return currency.contains('USD') ? 'USD' : 'BDT';
    return currencyOfType(typeField == null ? '' : _optionName(typeField, row[typeField.name]));
  }

  /// "DA Status" (a custom selection): submitted, approved, or nothing yet.
  static DeliveryAuthStatus _deliveryAuth(SaleOrderSchema schema, Map<String, dynamic> row) {
    final field = schema.order(OrderFieldKey.daStatus);
    if (field == null) return DeliveryAuthStatus.none;
    final value = row[field.name];
    if (value == null || value == false) return DeliveryAuthStatus.none;
    final text = '$value ${_optionName(field, value)}'.toLowerCase();
    if (text.contains('approv')) return DeliveryAuthStatus.approved;
    if (text.contains('submit') || text.contains('request') || text.contains('pending'))
      return DeliveryAuthStatus.submitted;
    return DeliveryAuthStatus.none;
  }

  static String _optionName(OdooField field, dynamic value) {
    if (field.isMany2one) return _name(value);
    if (field.isSelection) return field.selection.where((s) => s.$1 == value).map((s) => s.$2).firstOrNull ?? '';
    return '';
  }

  OrderOption? _optionFrom(OdooField? field, dynamic value) {
    if (field == null || value == null || value == false) return null;
    if (field.isMany2one) return _id(value) == null ? null : OrderOption(id: _id(value)!, name: _name(value));
    if (field.isSelection) {
      final index = field.selection.indexWhere((s) => s.$1 == value);
      return index < 0 ? null : OrderOption(id: index + 1, name: field.selection[index].$2);
    }
    return null;
  }

  /// The list's fields: what a row shows.
  List<String> _listFields(SaleOrderSchema schema) => schema.existingOrder([
    'name',
    'create_date',
    'write_date',
    'partner_id',
    'date_order',
    'state',
    'amount_total',
    'order_line',
    'currency_id',
    'invoice_status',
    'user_id',
    ?schema.order(OrderFieldKey.type)?.name,
    ?schema.order(OrderFieldKey.acceptanceNote)?.name,
    ?schema.order(OrderFieldKey.approvalDate)?.name,
    ?schema.order(OrderFieldKey.daStatus)?.name,
  ]);

  /// The signed-in user's orders: those they sell (Salesperson) or made from the app — Odoo may
  /// give a new order the customer's own salesperson instead of its creator.
  static List<dynamic> _mine(int? uid) => uid == null || uid <= 0
      ? const []
      : [
          '|',
          ['user_id', '=', uid],
          ['create_uid', '=', uid],
        ];

  /// The orders the signed-in user works with: their own ([_mine]); a zonal manager's zone (the
  /// orders they are Zonal Manager of); a divisional manager's division.
  Future<List<dynamic>> _scoped(int? uid) async {
    if (uid == null || uid <= 0) return const [];
    final scope = await _scope?.of(uid) ?? WorkScope.own;
    final schema = await _loadSchema();
    return switch (scope) {
      WorkScope.zone when schema.hasOrder('zonal_manager_id') => [
        ['zonal_manager_id', '=', uid],
      ],
      WorkScope.division when schema.hasOrder('divisional_manager_id') => [
        ['divisional_manager_id', '=', uid],
      ],
      _ => _mine(uid),
    };
  }

  /// "2026-12-14 06:00:00": a local time as Odoo stores it (UTC).
  static String _utc(DateTime local) {
    final u = local.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${_day(u)} ${two(u.hour)}:${two(u.minute)}:${two(u.second)}';
  }

  @override
  Future<Either<Failure, SalesOrderPage>> getOrders({
    SalesOrderQuery query = const SalesOrderQuery(),
    int offset = 0,
    int limit = SalesOrderPage.size,
  }) => _guard('orders', () async {
    final schema = await _loadSchema();
    final uid = await _uid();
    final search = query.search.trim();
    final domain = <dynamic>[
      ...await _scoped(uid),
      if (query.salespersonId case final id?) ['user_id', '=', id],
      // The app's status comes from Odoo's state (and its label): ask for the states that give it.
      if (query.status case final status?)
        [
          'state',
          'in',
          [
            for (final (value, _) in schema.states)
              if (_status(schema, value) == status) value,
          ],
        ],
      if (query.from case final f?) ['date_order', '>=', _utc(DateTime(f.year, f.month, f.day))],
      if (query.to case final t?) ['date_order', '<', _utc(DateTime(t.year, t.month, t.day + 1))],
      if (search.isNotEmpty) ...[
        '|',
        ['name', 'ilike', search],
        ['partner_id', 'ilike', search],
      ],
    ];
    final rows = await _odoo.searchRead(
      'sale.order',
      domain: domain,
      fields: _listFields(schema),
      limit: limit,
      offset: offset,
      order: 'date_order desc, id desc',
    );
    final total = await _odoo.call('sale.order', 'search_count', params: {'domain': domain});

    // Orders made offline and not sent yet, on top of the first page — when the filters let a
    // draft through.
    final onPhone = offset > 0 || (query.status != null && query.status != SalesOrderStatus.draft)
        ? const <SalesOrder>[]
        : [
            for (final o in await _ordersOnPhone())
              if ((query.from == null || !o.date.isBefore(query.from!)) &&
                  (query.to == null || o.date.isBefore(DateTime(query.to!.year, query.to!.month, query.to!.day + 1))) &&
                  (search.isEmpty ||
                      '${o.customerName} ${o.customerCode}'.toLowerCase().contains(search.toLowerCase())))
                o,
          ];
    return SalesOrderPage(
      orders: [...onPhone, for (final row in rows) _orderFrom(schema, row)],
      total: (total is int ? total : offset + rows.length) + onPhone.length,
    );
  });

  @override
  Future<Either<Failure, List<SalesOrder>>> getSalesSince(DateTime from) => _guard('dashboard', () async {
    final schema = await _loadSchema();
    final uid = await _uid();
    final rows = await _odoo.searchRead(
      'sale.order',
      domain: [
        ...await _scoped(uid),
        ['date_order', '>=', _utc(from)],
      ],
      fields: _listFields(schema),
      order: 'date_order desc',
    );
    return [for (final row in rows) _orderFrom(schema, row)];
  });

  @override
  Future<Either<Failure, SalesOrderDetail>> getOrder(int id) => _guard('order', () => _orderDetail(id));

  Future<SalesOrderDetail> _orderDetail(int id) async {
    final schema = await _loadSchema();
    final custom = [for (final key in OrderFieldKey.values) ?schema.order(key)?.name];
    final rows = await _odoo.read(
      'sale.order',
      [id],
      fields: schema.existingOrder([
        'name',
        'partner_id',
        'partner_invoice_id',
        'partner_shipping_id',
        'date_order',
        'create_date',
        'write_date',
        'validity_date',
        'state',
        'pricelist_id',
        'payment_term_id',
        'note',
        'amount_untaxed',
        'amount_tax',
        'amount_total',
        'order_line',
        'invoice_count',
        'message_attachment_count',
        'currency_id',
        'da_state',
        'lc_id',
        'credit_sales_or_lc',
        'invoice_status',
        'approval_log_line_ids',
        'delivery_status',
        'delivery_count',
        'amount_invoiced',
        'amount_to_invoice',
        'invoice_ids',
        ...custom,
      ]),
    );
    if (rows.isEmpty) throw const OdooException(status: 404);
    final row = rows.first;

    final lineFields = [for (final key in LineFieldKey.values) ?schema.line(key)?.name];
    final lineRows = await _odoo.searchRead(
      'sale.order.line',
      domain: [
        ['order_id', '=', id],
      ],
      fields: schema.existingLine([
        'product_id',
        'name',
        'product_uom_qty',
        'qty_delivered',
        'qty_invoiced',
        'price_unit',
        'price_subtotal',
        'display_type',
        'free_product',
        'sale_type',
        'program_reward_line_ids',
        'discount_product',
        'da_qty',
        'block_qty',
        'commission_price_validation',
        'unit_price_validation',
        ...lineFields,
      ]),
      order: 'sequence, id',
    );

    final partnerId = _id(row['partner_id']);
    final partner = partnerId == null
        ? const <String, dynamic>{}
        : (await _odoo.read(
                'res.partner',
                [partnerId],
                fields: await _existing('res.partner', const [
                  'name',
                  'ref',
                  'phone',
                  'mobile',
                  'credit',
                  'credit_limit',
                ]),
              )).firstOrNull ??
              const <String, dynamic>{};

    final pricelistId = _id(row['pricelist_id']);
    final knownPrices = _options?.pricelists.where((p) => p.id == pricelistId).firstOrNull;
    String field(OrderFieldKey key) => schema.order(key)?.name ?? '';
    String lineField(LineFieldKey key) => schema.line(key)?.name ?? '';

    // Delivery schedule per line (sale.order.line.schedule): scheduled, still to schedule.
    final schedules = <int, (double, double)>{};
    try {
      if ((await _fields('sale.order.line.schedule')).isNotEmpty) {
        for (final r in await _odoo.searchRead(
          'sale.order.line.schedule',
          domain: [
            ['sale_order_id', '=', id],
          ],
          fields: const ['sale_order_line_id', 'scheduled_qty', 'pending_schedule_qty'],
        )) {
          if (_id(r['sale_order_line_id']) case final lineId?) {
            schedules[lineId] = (_num(r['scheduled_qty']), _num(r['pending_schedule_qty']));
          }
        }
      }
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
    }

    final lines = [
      for (final item in lineRows)
        if (item['display_type'] == null || item['display_type'] == false)
          () {
            final (code, name) = _codeAndName(_name(item['product_id']));
            final productId = _id(item['product_id']);
            return SalesOrderLine(
              productId: productId,
              productCode: code,
              productName: name,
              description: _str(item['name']),
              qty: _num(item['product_uom_qty']),
              delivered: _num(item['qty_delivered']),
              invoiced: _num(item['qty_invoiced']),
              uom: _name(item[lineField(LineFieldKey.uom)]),
              packing: _name(item[lineField(LineFieldKey.packing)]),
              unitPrice: _num(item['price_unit']),
              // Without the pricelist loaded, the line's own price stands as its list price.
              listPrice: knownPrices == null
                  ? _num(item['price_unit'])
                  : (productId == null ? null : knownPrices.priceOf(productId)),
              commissionPercent: _num(item[lineField(LineFieldKey.commissionPercent)]),
              commissionUnit: _num(item[lineField(LineFieldKey.commissionUnit)]),
              discAmount: _num(item[lineField(LineFieldKey.discAmount)]),
              finalDisc: _num(item[lineField(LineFieldKey.finalDisc)]),
              id: item['id'] as int?,
              isOfferDiscount: item['discount_product'] == true,
              daQty: _num(item['da_qty']),
              blockedQty: _num(item['block_qty']),
              scheduledQty: schedules[item['id']]?.$1,
              pendingScheduleQty: schedules[item['id']]?.$2,
              commissionOutOfRange: item['commission_price_validation'] == true,
              priceNotApproved: item['unit_price_validation'] == true,
              isFree: item['free_product'] == true || item['sale_type'] == 'foc',
              offerNote: switch (RegExp(r'^\((.*?)\)').firstMatch(_str(item['name']))) {
                final m? when (item['free_product'] == true || item['sale_type'] == 'foc') => m.group(1)!.trim(),
                _ => '',
              },
            );
          }(),
    ];

    final causes = _causes(schema, row);
    final listed = _orderFrom(schema, row, causes: causes.length);
    final order = SalesOrder(
      id: listed.id,
      number: listed.number,
      customerCode: listed.customerCode,
      customerName: listed.customerName,
      date: listed.date,
      status: listed.status,
      typeName: listed.typeName,
      lineCount: lines.length,
      totalQty: lines.fold(0.0, (sum, line) => sum + line.qty),
      deliveredQty: lines.fold(0.0, (sum, line) => sum + line.delivered),
      invoicedQty: lines.fold(0.0, (sum, line) => sum + line.invoiced),
      total: listed.total,
      causeCount: listed.causeCount,
      currency: listed.currency,
      approvedAt: listed.approvedAt,
      deliveryAuth: listed.deliveryAuth,
      invoiceStatus: listed.invoiceStatus,
    );
    final (code, name) = _codeAndName(_name(row['partner_id']));
    final vatField = schema.order(OrderFieldKey.vat);
    final bondField = schema.order(OrderFieldKey.bond);
    final regionField = schema.order(OrderFieldKey.region);
    final vat = vatField == null ? null : _readTwoWay(vatField, row[vatField.name]);
    final bond = bondField == null ? null : _readTwoWay(bondField, row[bondField.name]);
    final region = regionField == null
        ? RegionType.local
        : (_optionName(regionField, row[regionField.name]).toLowerCase().contains('foreign')
              ? RegionType.foreign
              : RegionType.local);
    final typeOption = _optionFrom(schema.order(OrderFieldKey.type), row[field(OrderFieldKey.type)]);

    final header = OrderHeader(
      customer: Customer(
        id: partnerId ?? 0,
        code: _str(partner['ref']).isNotEmpty ? _str(partner['ref']) : code,
        name: _str(partner['name']).isNotEmpty ? _str(partner['name']) : name,
        balance: _num(partner['credit']),
        creditLimit: _num(partner['credit_limit']),
        phone: _str(partner['phone']).isNotEmpty ? _str(partner['phone']) : _str(partner['mobile']),
        salesChannelId: 0,
        pricelistId: pricelistId ?? 0,
        paymentTermId: _id(row['payment_term_id']) ?? 0,
      ),
      salesChannel: _optionFrom(schema.order(OrderFieldKey.salesChannel), row[field(OrderFieldKey.salesChannel)]),
      type: typeOption == null
          ? null
          : OrderType(
              id: typeOption.id,
              name: typeOption.name,
              isCredit: typeOption.name.toLowerCase().contains('credit'),
            ),
      pricelist: pricelistId == null ? null : Pricelist(id: pricelistId, name: _name(row['pricelist_id'])),
      invoiceAddress: _id(row['partner_invoice_id']) == null
          ? null
          : CustomerAddress(id: _id(row['partner_invoice_id'])!, label: '', address: _name(row['partner_invoice_id'])),
      deliveryAddress: _id(row['partner_shipping_id']) == null
          ? null
          : CustomerAddress(
              id: _id(row['partner_shipping_id'])!,
              label: '',
              address: _name(row['partner_shipping_id']),
            ),
      deliveryMode: _optionFrom(schema.order(OrderFieldKey.deliveryMode), row[field(OrderFieldKey.deliveryMode)]),
      operatingUnit: _optionFrom(schema.order(OrderFieldKey.operatingUnit), row[field(OrderFieldKey.operatingUnit)]),
      paymentTerm: _id(row['payment_term_id']) == null
          ? null
          : OrderOption(id: _id(row['payment_term_id'])!, name: _name(row['payment_term_id'])),
      region: region,
      vat: vat == null ? null : (vat ? VatType.vat : VatType.nonVat),
      bond: bond == null ? null : (bond ? BondType.bonded : BondType.nonBonded),
      demo: row[field(OrderFieldKey.demo)] == true,
      expiration: _date(row['validity_date']) ?? order.date.add(const Duration(days: 30)),
      poReference: _str(row[field(OrderFieldKey.poReference)]),
      poDate: _date(row[field(OrderFieldKey.poDate)]),
      note: _plain(row['note']),
    );

    final created = _date(row['create_date']) ?? order.date;
    final changed = _date(row['write_date']) ?? created;
    final logs = await _approvalEvents(schema, row['approval_log_line_ids']);
    final payment = await _payment(row['invoice_ids']);
    // The offers the lines got: the programs of their applied reward rules.
    final rewardIds = {
      for (final item in lineRows)
        for (final x in (item['program_reward_line_ids'] as List? ?? const []))
          if (x is int) x,
    };
    var applied = <String>[];
    if (rewardIds.isNotEmpty) {
      try {
        final rules = await _odoo.read('sales.program.reward.line', rewardIds.toList(), fields: const ['parent_id']);
        applied = {
          for (final r in rules)
            if (_name(r['parent_id']).isNotEmpty) _name(r['parent_id']),
        }.toList();
      } on OdooException catch (e) {
        if (OdooClient.isUnreachable(e)) rethrow;
      }
    }

    return SalesOrderDetail(
      appliedPrograms: applied,
      daStatus: switch (schema.orderFields['da_state']) {
        final OdooField f when row['da_state'] is String =>
          f.selection.where((x) => x.$1 == row['da_state']).map((x) => x.$2).firstOrNull ?? '${row['da_state']}',
        _ => '',
      },
      lcReference: _name(row['lc_id']),
      salesType: _str(row['credit_sales_or_lc']),
      order: order,
      header: header,
      quotationDate: created,
      lines: lines,
      causes: causes,
      events: [
        SalesOrderEvent(status: SalesOrderStatus.draft, at: created),
        if (logs.isNotEmpty)
          ...logs
        else if (order.status != SalesOrderStatus.draft)
          SalesOrderEvent(status: order.status, at: changed),
      ],
      taxable: _num(row['amount_untaxed']),
      vatAmount: _num(row['amount_tax']),
      total: _num(row['amount_total']),
      commission: lines.fold(
        0.0,
        (sum, line) => sum + line.gross * line.commissionPercent / 100 + line.qty * line.commissionUnit,
      ),
      documentCount: (row['message_attachment_count'] as num?)?.toInt() ?? 0,
      invoiceCount: (row['invoice_count'] as num?)?.toInt() ?? 0,
      deliveryStatus: switch (schema.orderFields['delivery_status']) {
        final OdooField f when row[f.name] is String =>
          f.selection.where((s) => s.$1 == row[f.name]).map((s) => s.$2).firstOrNull ?? '${row[f.name]}',
        _ => '',
      },
      deliveryCount: (row['delivery_count'] as num?)?.toInt() ?? 0,
      amountInvoiced: row.containsKey('amount_invoiced') ? _num(row['amount_invoiced']) : null,
      amountToInvoice: row.containsKey('amount_to_invoice') ? _num(row['amount_to_invoice']) : null,
      amountPaid: payment?.$1,
      amountDue: payment?.$2,
      piReference: switch (schema.order(OrderFieldKey.piReference)) {
        final OdooField f when f.isMany2one => _name(row[f.name]),
        final OdooField f => _str(row[f.name]),
        null => '',
      },
    );
  }

  @override
  Future<Either<Failure, SalesOrderDetail>> submitDraft(int id) => _guard('submit', () async {
    await _submit(id);
    return _orderDetail(id);
  });

  @override
  /// The order's PDF through its portal link (`get_portal_url`, as Odoo's own "Download"): no
  /// sign-in needed, the link carries the order's access token. Saved under the app's documents as
  /// `order_pdfs/<number>.pdf`, so it opens offline later too.
  @override
  Future<Either<Failure, String>> downloadOrderPdf(int id, String number) => _guard('pdf', () async {
    final folder = Directory('${(await getApplicationDocumentsDirectory()).path}/order_pdfs');
    if (!folder.existsSync()) await folder.create(recursive: true);
    final name = (number.trim().isEmpty || number == '—' ? 'order-$id' : number).replaceAll(
      RegExp(r'[^A-Za-z0-9._-]'),
      '_',
    );
    final file = File('${folder.path}/$name.pdf');
    try {
      final url = await _odoo.call(
        'sale.order',
        'get_portal_url',
        ids: [id],
        params: {'report_type': 'pdf', 'download': true},
      );
      final bytes = await _odoo.download('$url');
      await file.writeAsBytes(bytes, flush: true);
      developer.log('PDF of sale.order $id saved: ${file.path} (${bytes.length} bytes)', name: 'odoo');
      return file.path;
    } on OdooException catch (e) {
      // Offline: the copy from an earlier download.
      if (OdooClient.isUnreachable(e) && file.existsSync()) return file.path;
      rethrow;
    }
  });

  /// Cancels with the server's own confirmation: this Odoo (`base_cancel_confirm`) only cancels an
  /// order marked `cancel_confirm` with a `cancel_reason`; otherwise `action_cancel` just opens a
  /// "confirm cancel" wizard. So the order is marked first, then cancelled; any wizard Odoo still
  /// opens is filled in and confirmed. Then it checks the order really is cancelled.
  Future<Either<Failure, SalesOrderDetail>> cancelOrder(int id, {String reason = ''}) => _guard('cancel', () async {
    final schema = await _loadSchema();
    final why = reason.trim().isEmpty ? 'Cancelled from the GBSERP app' : reason.trim();
    if (schema.hasOrder('cancel_confirm')) {
      await _odoo.call(
        'sale.order',
        'write',
        ids: [id],
        params: {
          'vals': {'cancel_confirm': true, if (schema.hasOrder('cancel_reason')) 'cancel_reason': why},
        },
      );
    }
    final result = await _odoo.call('sale.order', 'action_cancel', ids: [id]);
    developer.log('Cancel sale.order $id → ${result is Map ? result['res_model'] : result}', name: 'odoo');
    await _runWizard(result, depth: 0, cancelling: true, reason: why);

    final state = (await _odoo.read('sale.order', [id], fields: const ['state'])).firstOrNull?['state'];
    if (state != 'cancel') {
      throw OdooException(
        status: 422,
        message:
            'Odoo did not cancel this order (it is "$state"). It may have deliveries or invoices — '
            'cancel those first, or ask your manager.',
      );
    }
    return _orderDetail(id);
  });

  // --- Customers ------------------------------------------------------------------------------

  @override
  Future<Either<Failure, List<CustomerActivity>>> getMyCustomers() async {
    // A zonal / divisional manager: the customers their area's orders were for.
    final List<int>? area;
    try {
      area = await _areaCustomerIds();
    } on OdooException catch (e) {
      return Left(e.toFailure());
    }
    if (area != null && area.isEmpty) return const Right(<CustomerActivity>[]);
    var customers = area != null ? await _customersFrom('', ids: area) : await _customersFrom('', mine: true);
    // A user with no customers of their own (a manager, admin): everyone's, up to the limit.
    if (customers.fold((_) => false, (list) => list.isEmpty)) customers = await _customersFrom('', everyone: true);
    final list = customers.fold((_) => null, (l) => l);
    if (list == null) return customers.fold((failure) => Left(failure), (_) => const Right([]));
    if (list.isEmpty) return const Right(<CustomerActivity>[]);
    final last = <int, (DateTime?, int)>{};
    try {
      last.addAll(await _lastOrders([for (final c in list) c.id]));
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) return Left(e.toFailure());
      developer.log('Last orders not read: $e', name: 'odoo');
    }
    return Right([
      for (final c in list) CustomerActivity(customer: c, lastOrder: last[c.id]?.$1, orderCount: last[c.id]?.$2 ?? 0),
    ]);
  }

  @override
  Future<Either<Failure, List<TeamMember>>> getTeam() => _guard('team', () async {
    final uid = await _uid();
    if (uid == null || uid <= 0) return const <TeamMember>[];
    final scope = await _scope?.of(uid) ?? WorkScope.own;
    if (!scope.isArea) return const <TeamMember>[];
    final domain = [
      ...await _scoped(uid),
      ['state', '!=', 'cancel'],
      ['user_id', '!=', false],
    ];
    final team = <int, TeamMember>{};
    try {
      final groups = await _odoo.call(
        'sale.order',
        'formatted_read_group',
        params: {
          'domain': domain,
          'groupby': ['user_id'],
          'aggregates': ['date_order:max', '__count'],
        },
      );
      for (final g in (groups as List).whereType<Map>()) {
        final id = _id(g['user_id']);
        if (id == null) continue;
        team[id] = TeamMember(
          id: id,
          name: _name(g['user_id']),
          orders: (g['__count'] as num?)?.toInt() ?? 0,
          lastOrder: _date(g['date_order:max']),
        );
      }
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
      // No grouped read: the orders themselves.
      final rows = await _odoo.searchRead(
        'sale.order',
        domain: domain,
        fields: const ['user_id', 'date_order'],
        limit: 20000,
      );
      for (final r in rows) {
        final id = _id(r['user_id']);
        if (id == null) continue;
        final date = _date(r['date_order']);
        final seen = team[id];
        final before = seen?.lastOrder;
        team[id] = TeamMember(
          id: id,
          name: _name(r['user_id']),
          orders: (seen?.orders ?? 0) + 1,
          // The later of what was seen and this order.
          lastOrder: before == null || (date != null && date.isAfter(before)) ? date : before,
        );
      }
    }
    developer.log('Team of user $uid: ${team.length} salespeople', name: 'odoo');
    return team.values.toList()
      ..sort((a, b) => (b.lastOrder ?? DateTime(1900)).compareTo(a.lastOrder ?? DateTime(1900)));
  });

  /// For a zonal or divisional manager, the customers of their area's orders (any state but
  /// cancelled); null for a salesperson.
  Future<List<int>?> _areaCustomerIds() async {
    final uid = await _uid();
    if (uid == null || uid <= 0) return null;
    final scope = await _scope?.of(uid) ?? WorkScope.own;
    if (!scope.isArea) return null;
    try {
      final rows = await _odoo.searchRead(
        'sale.order',
        domain: [
          ...await _scoped(uid),
          ['state', '!=', 'cancel'],
        ],
        fields: const ['partner_id'],
        limit: 10000,
      );
      return {for (final r in rows) ?_id(r['partner_id'])}.toList();
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
      developer.log('Area customers not read: $e', name: 'odoo');
      return null;
    }
  }

  /// Each customer's last order date and number of orders (not cancelled, anyone's): Odoo's
  /// grouped read when it has one, else the orders themselves.
  Future<Map<int, (DateTime?, int)>> _lastOrders(List<int> customerIds) async {
    final domain = [
      ['partner_id', 'in', customerIds],
      ['state', '!=', 'cancel'],
    ];
    final out = <int, (DateTime?, int)>{};
    try {
      final groups = await _odoo.call(
        'sale.order',
        'formatted_read_group',
        params: {
          'domain': domain,
          'groupby': ['partner_id'],
          'aggregates': ['date_order:max', '__count'],
        },
      );
      for (final g in (groups as List).whereType<Map>()) {
        final id = _id(g['partner_id']);
        if (id == null) continue;
        out[id] = (_date(g['date_order:max']), (g['__count'] as num?)?.toInt() ?? 0);
      }
      return out;
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
      developer.log('Grouped read not available ($e); reading orders', name: 'odoo');
    }
    final rows = await _odoo.searchRead(
      'sale.order',
      domain: domain,
      fields: const ['partner_id', 'date_order'],
      order: 'date_order desc',
      limit: 20000,
    );
    for (final r in rows) {
      final id = _id(r['partner_id']);
      if (id == null) continue;
      final seen = out[id];
      out[id] = (seen?.$1 ?? _date(r['date_order']), (seen?.$2 ?? 0) + 1);
    }
    return out;
  }

  @override
  Future<Either<Failure, List<SalesOrder>>> getCustomerOrders(int customerId, {int limit = 10}) =>
      _guard('customer orders', () async {
        final schema = await _loadSchema();
        final rows = await _odoo.searchRead(
          'sale.order',
          domain: [
            ['partner_id', 'child_of', customerId],
          ],
          fields: _listFields(schema),
          limit: limit,
          order: 'date_order desc, id desc',
        );
        return [for (final row in rows) _orderFrom(schema, row)];
      });

  // --- Approvals ------------------------------------------------------------------------------

  /// The order's approver fields this server has: who approves at each level.
  Future<List<String>> _approverFields() async =>
      _existing('sale.order', const ['approver_user_id', 'zonal_manager_id', 'divisional_manager_id']);

  /// The (sales channel, order state) pairs the signed-in user approves at: from each channel's
  /// approval levels (`sale.order.channel.line`), a level whose group the user is in. The first
  /// level (the salesperson's own submit) and the final one are not approvals. A `draft` level is
  /// one (e.g. Head of Sale after the zone), so it is kept.
  Future<Set<(int, String)>> _myApprovalSteps() async => (await _myApprovalStepsNamed()).keys.toSet();

  /// [_myApprovalSteps] with a label for each: "Adhesive Retail · Zone".
  Future<Map<(int, String), String>> _myApprovalStepsNamed() async {
    final uid = await _uid();
    if (uid == null || uid <= 0) return {};
    const lineModel = 'sale.order.channel.line';
    final lineFields = await _fields(lineModel);
    if (!lineFields.containsKey('approval_group') || !lineFields.containsKey('sale_order_state')) return {};

    // The user's groups, implied ones included (Odoo 19: all_group_ids; before: groups_id).
    final userFields = await _fields('res.users');
    final groupField = ['all_group_ids', 'groups_id', 'group_ids'].where(userFields.containsKey).firstOrNull;
    if (groupField == null) return {};
    final user = (await _odoo.read('res.users', [uid], fields: [groupField])).firstOrNull ?? const {};
    final groups = {
      for (final g in (user[groupField] as List? ?? const []))
        if (g is int) g,
    };

    final lines = await _odoo.searchRead(
      lineModel,
      fields: const ['sale_order_channel_id', 'level', 'approval_group', 'sale_order_state', 'is_final_state'],
      order: 'sale_order_channel_id, level',
    );
    final firstLevel = <int, int>{};
    for (final l in lines) {
      final ch = _id(l['sale_order_channel_id']);
      final level = (l['level'] as num?)?.toInt() ?? 0;
      if (ch != null && level < (firstLevel[ch] ?? 1 << 30)) firstLevel[ch] = level;
    }
    final schema = await _loadSchema();
    String stateLabel(String state) => schema.states.where((x) => x.$1 == state).map((x) => x.$2).firstOrNull ?? state;

    final steps = <(int, String), String>{};
    for (final l in lines) {
      final ch = _id(l['sale_order_channel_id']);
      final group = _id(l['approval_group']);
      final state = _str(l['sale_order_state']);
      final level = (l['level'] as num?)?.toInt() ?? 0;
      if (ch == null || group == null || state.isEmpty || l['is_final_state'] == true) continue;
      if (level == firstLevel[ch] || !groups.contains(group)) continue;
      steps[(ch, state)] = '${_name(l['sale_order_channel_id'])} · ${stateLabel(state)}';
    }
    developer.log(
      'Approval steps of user $uid (${groups.length} groups, ${lines.length} channel lines): $steps',
      name: 'odoo',
    );
    return steps;
  }

  @override
  Future<Either<Failure, List<String>>> myApprovalLevels() => _guard('approval levels', () async {
    final schema = await _loadSchema();
    final steps = schema.hasOrder('sale_channel_id') ? await _myApprovalStepsNamed() : <(int, String), String>{};
    return steps.values.toSet().toList()..sort();
  });

  @override
  Future<Either<Failure, List<SalesOrder>>> getApprovals() => _guard('approvals', () async {
    final schema = await _loadSchema();
    final uid = await _uid();
    if (uid == null || uid <= 0) return <SalesOrder>[];
    final channelField = schema.hasOrder('sale_channel_id') ? 'sale_channel_id' : null;
    final steps = channelField == null ? <(int, String)>{} : await _myApprovalSteps();
    final approvers = await _approverFields();
    final waiting = [
      for (final (value, _) in schema.states)
        if (_status(schema, value) case SalesOrderStatus.salesApproval || SalesOrderStatus.zonalApproval) value,
    ];

    // Each way of being the approver, OR-ed: a channel step the user's group approves, or being
    // named on the order (approver / zonal / divisional manager) while it waits.
    final terms = <List<dynamic>>[
      for (final (ch, state) in steps)
        [
          '&',
          [channelField, '=', ch],
          ['state', '=', state],
        ],
      if (waiting.isNotEmpty)
        for (final f in approvers)
          [
            '&',
            [f, '=', uid],
            ['state', 'in', waiting],
          ],
    ];
    if (terms.isEmpty) return <SalesOrder>[];
    final domain = <dynamic>[for (var i = 1; i < terms.length; i++) '|', for (final t in terms) ...t];
    final rows = await _odoo.searchRead(
      'sale.order',
      domain: domain,
      fields: _listFields(schema),
      order: 'date_order asc, id asc',
      limit: 200,
    );
    return [for (final row in rows) _orderFrom(schema, row)];
  });

  @override
  Future<Either<Failure, bool>> isApproverOf(int id) => _guard('approver', () async {
    final schema = await _loadSchema();
    final uid = await _uid();
    if (uid == null) return false;
    final approvers = await _approverFields();
    final row =
        (await _odoo.read(
          'sale.order',
          [id],
          fields: ['state', if (schema.hasOrder('sale_channel_id')) 'sale_channel_id', ...approvers],
        )).firstOrNull ??
        const {};
    final state = _str(row['state']);
    final channel = _id(row['sale_channel_id']);
    if (channel != null && (await _myApprovalSteps()).contains((channel, state))) return true;
    final waiting = _status(schema, state);
    if (waiting != SalesOrderStatus.salesApproval && waiting != SalesOrderStatus.zonalApproval) return false;
    return approvers.any((f) => _id(row[f]) == uid);
  });

  /// The order form's approve (or reject) button for an order in [status]: by its name and label;
  /// at the zone's level the zone's own button first.
  Future<String?> _approvalButton(String state, {required bool approve, bool retail = false}) async {
    // Only the buttons the web shows for this state: zonal_approve at "zone", action_confirm at
    // "validate", action_done at "sale"…
    final buttons = await _buttonsShownIn(state);
    final want = approve ? RegExp(r'approv|validat') : RegExp(r'reject|refuse|disapprov');
    final avoid = approve ? RegExp(r'reject|refuse|disapprov|cancel|reset|submit|back') : RegExp(r'^$');
    var hits = [
      for (final b in buttons)
        if (b.$1.isNotEmpty && want.hasMatch('${b.$1} ${b.$2}') && !avoid.hasMatch('${b.$1} ${b.$2}')) b,
    ];
    // At the "draft" level (Head of Sale, after the zone) the web's button is a Submit: retail
    // orders `action_sale_order_submit`, corporate `action_submit`. Never the salesperson's own
    // `action_to_submit`.
    if (hits.isEmpty && approve) {
      final submits = [
        for (final b in buttons)
          if (b.$1 != 'action_to_submit' &&
              RegExp(r'submit').hasMatch('${b.$1} ${b.$2}') &&
              !RegExp(r'reset|cancel|reject').hasMatch(b.$1))
            b,
      ];
      final mine = retail ? 'action_sale_order_submit' : 'action_submit';
      hits = [...submits.where((b) => b.$1 == mine), ...submits.where((b) => b.$1 != mine)];
    }
    // No reject button on this form: the web turns an order down with its "Reset to Draft".
    if (hits.isEmpty && !approve) {
      hits = [
        for (final b in buttons)
          if (RegExp(r'reset').hasMatch('${b.$1} ${b.$2}')) b,
      ];
    }
    if (hits.isEmpty) return null;
    final best = hits.first;
    developer.log('${approve ? 'Approve' : 'Reject'} at "$state" → sale.order.${best.$1} ("${best.$2}")', name: 'odoo');
    return best.$1;
  }

  @override
  Future<Either<Failure, SalesOrderDetail>> approveOrder(int id) => _decide(id, approve: true);

  @override
  Future<Either<Failure, SalesOrderDetail>> rejectOrder(int id, {String reason = ''}) =>
      _decide(id, approve: false, reason: reason);

  /// Approves or rejects with the order form's own button (and any wizard it opens), then checks
  /// the order really moved on, and notes in its chatter who did it from the app (the app's calls
  /// run on one API key, so Odoo itself would name the key's user).
  Future<Either<Failure, SalesOrderDetail>> _decide(int id, {required bool approve, String reason = ''}) =>
      _guard(approve ? 'approve' : 'reject', () async {
        final schema = await _loadSchema();
        final before = (await _odoo.read('sale.order', [id], fields: const ['state'])).firstOrNull?['state'];
        final method = await _approvalButton(_str(before), approve: approve, retail: await _isRetail(id));
        if (method == null) {
          throw OdooException(
            status: 422,
            message: approve
                ? 'This server has no approve button the app can use. Approve the order on the web.'
                : 'This server has no reject button the app can use. Reject the order on the web.',
          );
        }
        final why = reason.trim();
        if (!approve && why.isNotEmpty) {
          for (final f in const ['reject_reason', 'rejection_reason']) {
            if (schema.hasOrder(f)) {
              await _odoo.call(
                'sale.order',
                'write',
                ids: [id],
                params: {
                  'vals': {f: why},
                },
              );
              break;
            }
          }
        }
        final result = await _odoo.call('sale.order', method, ids: [id]);
        await _runWizard(result, depth: 0, rejecting: !approve, reason: why);

        final after = (await _odoo.read('sale.order', [id], fields: const ['state'])).firstOrNull?['state'];
        if (after == before) {
          throw OdooException(
            status: 422,
            message:
                'Odoo did not ${approve ? 'approve' : 'reject'} this order (it is still "$after"). '
                'Open it on the web to see why.',
          );
        }
        final who = await _userName?.call() ?? '';
        try {
          await _odoo.call(
            'sale.order',
            'message_post',
            ids: [id],
            params: {
              'body':
                  '${approve ? 'Approved' : 'Rejected'} in the GBSERP app${who.isEmpty ? '' : ' by $who'}'
                  '${why.isEmpty ? '' : ': $why'}',
              'message_type': 'comment',
              'subtype_xmlid': 'mail.mt_note',
            },
          );
        } on OdooException catch (e) {
          developer.log('Approval note not posted: $e', name: 'odoo');
        }
        return _orderDetail(id);
      });

  /// The trade offers' free products, as on the web: Odoo's own `so_free_product_lines` adds the
  /// free lines the order qualifies for. Without such a method, or when Odoo says there is
  /// nothing to add, the order is saved as it is.
  Future<void> _freeLines(int id) async {
    if (!(await _loadSchema()).hasOrder('sales_program_ids')) return;
    try {
      final result = await _odoo.call('sale.order', 'so_free_product_lines', ids: [id]);
      await _runWizard(result, depth: 0);
      developer.log('Free product lines applied on order $id', name: 'odoo');
    } on OdooException catch (e) {
      if (OdooClient.isUnreachable(e)) rethrow;
      developer.log('Free product lines not applied on $id: $e', name: 'odoo');
    }
  }

  /// The operating units the web form offers: the signed-in user's own (`user_ids = uid`).
  Future<List<OrderOption>> _myOperatingUnits() async {
    final field = (await _loadSchema()).order(OrderFieldKey.operatingUnit);
    final relation = field?.relation;
    if (field == null || relation == null || !field.isMany2one) return _choices(OrderFieldKey.operatingUnit);
    final uid = await _uid();
    final fields = await _fields(relation);
    if (uid == null || uid <= 0 || !fields.containsKey('user_ids')) return _records(relation);
    final mine = await _records(
      relation,
      domain: [
        ['user_ids', '=', uid],
      ],
    );
    // Nobody set the user on any unit: rather all than none.
    return mine.isNotEmpty ? mine : _records(relation);
  }

  // --- The web form's onchange ----------------------------------------------------------------

  @override
  Future<OrderSuggestion?> suggest({
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required List<String> changed,
  }) async {
    if (header.customer.isNone) return null;
    try {
      final schema = await _loadSchema();
      final kept = [
        for (final x in lines)
          if (x.qty > 0) x,
      ];
      final values = <String, dynamic>{
        'partner_id': header.customer.id,
        if (header.invoiceAddress case final a? when schema.hasOrder('partner_invoice_id')) 'partner_invoice_id': a.id,
        if (header.deliveryAddress case final a? when schema.hasOrder('partner_shipping_id'))
          'partner_shipping_id': a.id,
        if (header.pricelist case final p?) 'pricelist_id': p.id,
        if (header.paymentTerm case final t? when schema.hasOrder('payment_term_id')) 'payment_term_id': t.id,
        ..._customOrderValues(schema, header),
        'order_line': [
          for (final (i, line) in kept.indexed)
            [
              0,
              'virtual_${i + 1}',
              {'product_id': line.product.id, 'product_uom_qty': line.qty, ..._customLineValues(schema, line)},
            ],
        ],
      };
      await _fillFromChannel(schema, values);

      final header0 = [
        for (final f in const [
          'pricelist_id',
          'payment_term_id',
          'partner_invoice_id',
          'partner_shipping_id',
          'type_id',
          'currency_id',
          'customer_balance',
          'credit_limit',
          'sales_program_ids',
          'sale_channel_id',
        ])
          if (schema.hasOrder(f)) f,
        if (schema.order(OrderFieldKey.operatingUnit)?.name case final f?) f,
      ];
      // The line fields the web form fills in besides the price: commission, discounts, packing.
      final lineExtra = <LineFieldKey, String>{
        for (final key in const [
          LineFieldKey.commissionPercent,
          LineFieldKey.commissionUnit,
          LineFieldKey.discAmount,
          LineFieldKey.finalDisc,
          LineFieldKey.packing,
        ])
          if (schema.line(key)?.name case final name?) key: name,
      };
      final result = await _odoo.call(
        'sale.order',
        'onchange',
        params: {
          'values': values,
          'field_names': changed,
          'fields_spec': {
            for (final f in header0) f: <String, dynamic>{},
            'partner_id': <String, dynamic>{},
            'order_line': {
              'fields': {
                'product_id': <String, dynamic>{},
                'product_uom_qty': <String, dynamic>{},
                'price_unit': <String, dynamic>{},
                for (final f in lineExtra.values) f: <String, dynamic>{},
              },
            },
          },
        },
      );
      final value = result is Map && result['value'] is Map ? result['value'] as Map : const {};
      int? idOf(dynamic v) => switch (v) {
        final int id => id,
        [final int id, ...] => id,
        {'id': final int id} => id,
        _ => null,
      };
      double? numOf(dynamic v) => v is num ? v.toDouble() : null;

      // Lines: Odoo answers per virtual id; a line it adds (a sales program's free product) has
      // its own.
      final prices = <int, double>{};
      final lineValues = <int, OdooLineValues>{};
      final extra = <OrderSuggestionLine>[];
      if (value['order_line'] case final List<dynamic> commands) {
        for (final c in commands) {
          if (c is! List || c.length < 3 || c[2] is! Map) continue;
          final v = c[2] as Map;
          final ref = '${c[1]}';
          final at = ref.startsWith('virtual_') ? (int.tryParse(ref.substring(8)) ?? 0) - 1 : -1;
          if (at >= 0 && at < kept.length) {
            final pid = kept[at].product.id;
            if (numOf(v['price_unit']) case final p?) prices[pid] = p;
            double? extraNum(LineFieldKey key) => lineExtra[key] == null ? null : numOf(v[lineExtra[key]]);
            lineValues[pid] = OdooLineValues(
              price: numOf(v['price_unit']),
              commissionPercent: extraNum(LineFieldKey.commissionPercent),
              commissionUnit: extraNum(LineFieldKey.commissionUnit),
              discAmount: extraNum(LineFieldKey.discAmount),
              finalDisc: extraNum(LineFieldKey.finalDisc),
              packingId: lineExtra[LineFieldKey.packing] == null ? null : idOf(v[lineExtra[LineFieldKey.packing]]),
            );
          } else if (idOf(v['product_id']) case final pid?) {
            extra.add(
              OrderSuggestionLine(
                productId: pid,
                qty: numOf(v['product_uom_qty']) ?? 0,
                price: numOf(v['price_unit']) ?? 0,
              ),
            );
          }
        }
      }
      final opField = schema.order(OrderFieldKey.operatingUnit)?.name;
      final suggestion = OrderSuggestion(
        pricelistId: value.containsKey('pricelist_id') ? idOf(value['pricelist_id']) : null,
        paymentTermId: value.containsKey('payment_term_id') ? idOf(value['payment_term_id']) : null,
        invoiceAddressId: value.containsKey('partner_invoice_id') ? idOf(value['partner_invoice_id']) : null,
        deliveryAddressId: value.containsKey('partner_shipping_id') ? idOf(value['partner_shipping_id']) : null,
        typeId: value.containsKey('type_id') ? idOf(value['type_id']) : null,
        salesChannelId: value.containsKey('sale_channel_id') ? idOf(value['sale_channel_id']) : null,
        operatingUnitId: opField != null && value.containsKey(opField) ? idOf(value[opField]) : null,
        balance: numOf(value['customer_balance']),
        creditLimit: numOf(value['credit_limit']),
        programIds: switch (value['sales_program_ids']) {
          final List<dynamic> ids => [for (final x in ids) ?idOf(x)],
          _ => null,
        },
        prices: prices,
        lineValues: lineValues,
        extraLines: extra,
      );
      developer.log('Onchange $changed → $suggestion', name: 'odoo');
      return suggestion;
    } catch (e) {
      developer.log('Onchange $changed not answered: $e', name: 'odoo');
      return null;
    }
  }

  // --- Sales programs (trade offers) ----------------------------------------------------------

  @override
  Future<Either<Failure, List<SalesProgram>>> programsFor({required Customer customer, List<int> ids = const []}) =>
      _guard('sales programs', () async {
        final fields = await _fields('sales.program');
        if (fields.isEmpty) return <SalesProgram>[];
        final today = _day(DateTime.now());
        final rows = await _odoo.searchRead(
          'sales.program',
          domain: ids.isNotEmpty
              ? [
                  ['id', 'in', ids],
                ]
              : [
                  ['state', '=', 'done'],
                  ['start_date', '<=', today],
                  ['end_date', '>=', today],
                  if (customer.functionalUnitIds.isNotEmpty) ['branch_id', 'in', customer.functionalUnitIds],
                  // For this customer by name, or for every customer of the area.
                  '|',
                  [
                    'partner_ids',
                    'in',
                    [customer.id],
                  ],
                  ['program_type', '!=', 'partner'],
                ],
          fields: await _existing('sales.program', const [
            'name',
            'start_date',
            'end_date',
            'branch_id',
            'program_type',
            'reward_type',
            'customer_type_id',
            'product_ids',
            'reward_lines',
          ]),
          order: 'priority, end_date',
          limit: 30,
        );
        // Each program's rules (which product, how many, what is free).
        final rewardIds = [
          for (final r in rows) ...[
            for (final id in (r['reward_lines'] as List? ?? const []))
              if (id is int) id,
          ],
        ];
        final rewards = <int, List<ProgramReward>>{};
        if (rewardIds.isNotEmpty) {
          try {
            final lines = await _odoo.read(
              'sales.program.reward.line',
              rewardIds,
              fields: await _existing('sales.program.reward.line', const [
                'parent_id',
                'product_product',
                'product_variant_ids',
                'reward_type',
                'min_qty',
                'each_x_qty',
                'gift_qty',
                'free_product_product',
                'free_max_limit',
                'discount_percentage',
                'discount_amount',
                'uom_id',
              ]),
            );
            final programProducts = {
              for (final r in rows)
                r['id'] as int: [
                  for (final id in (r['product_ids'] as List? ?? const []))
                    if (id is int) id,
                ],
            };
            for (final x in lines) {
              final parent = _id(x['parent_id']);
              if (parent == null) continue;
              // The rule's product; else its variants; else the program's products.
              final buy = [
                ?_id(x['product_product']),
                for (final id in (x['product_variant_ids'] as List? ?? const []))
                  if (id is int) id,
              ];
              (rewards[parent] ??= []).add(
                ProgramReward(
                  productIds: buy.isNotEmpty ? buy : (programProducts[parent] ?? const []),
                  productName: _name(x['product_product']),
                  minQty: _num(x['min_qty']),
                  eachQty: _num(x['each_x_qty']),
                  giftQty: _num(x['gift_qty']),
                  freeProductId: _id(x['free_product_product']),
                  freeProductName: _name(x['free_product_product']),
                  maxFree: _num(x['free_max_limit']),
                  isFreeProduct: x['reward_type'] != 'discount',
                  discountPercent: _num(x['discount_percentage']),
                  discountAmount: _num(x['discount_amount']),
                  uom: _name(x['uom_id']),
                ),
              );
            }
          } on OdooException catch (e) {
            if (OdooClient.isUnreachable(e)) rethrow;
            developer.log('Program rules not readable: $e', name: 'odoo');
          }
        }
        return [
          for (final r in rows)
            SalesProgram(
              id: r['id'] as int,
              name: _str(r['name']),
              until: _date(r['end_date']),
              unit: _name(r['branch_id']),
              customerType: _name(r['customer_type_id']),
              freeProduct: r['reward_type'] == 'free_product',
              forThisCustomer: r['program_type'] == 'partner',
              rewards: rewards[r['id']] ?? const [],
            ),
        ];
      });

  // --- Approved prices (gbs_product_sales_pricelist) ------------------------------------------

  @override
  Future<Either<Failure, Map<int, ApprovedPrice>>> approvedPrices({
    required Customer customer,
    required int unitId,
    required String customerType,
    int? paymentTermId,
    String? currency,
  }) => _guard('approved prices', () async {
    const model = 'product.sale.history.line';
    final fields = await _fields(model);
    if (fields.isEmpty) return <int, ApprovedPrice>{};
    final rows = await _odoo.searchRead(
      model,
      domain: [
        // Active lines are the prices in force (a newer approval archives the old one).
        ['functional_unit', '=', unitId],
        ['customer_type', '=', customerType],
        '|',
        ['partner_id', '=', false],
        ['partner_id', '=', customer.id],
      ],
      fields: await _existing(model, const [
        'product_id',
        'partner_id',
        'new_price',
        'discount',
        'commission_per_unit',
        'payment_term_id',
        'currency_id',
        'approve_price_date',
        'product_package_mode',
      ]),
      order: 'approve_price_date desc, id desc',
      limit: 10000,
    );

    // The best line per product: for this customer > for everyone; this payment term > none (a
    // line for another term doesn't apply); no packing mode before one; then the latest.
    int score(Map<String, dynamic> r) =>
        (_id(r['partner_id']) == customer.id ? 4 : 0) +
        (paymentTermId != null && _id(r['payment_term_id']) == paymentTermId ? 2 : 0) +
        (_id(r['product_package_mode']) == null ? 1 : 0);
    final best = <int, (int, Map<String, dynamic>)>{};
    // Per product and packing unit: the best price for that packing.
    final byPacking = <int, Map<int, (int, double)>>{};
    for (final r in rows) {
      final pid = _id(r['product_id']);
      if (pid == null) continue;
      final term = _id(r['payment_term_id']);
      if (term != null && term != paymentTermId) continue;
      final cur = _name(r['currency_id']);
      if (currency != null && cur.isNotEmpty && cur.toUpperCase() != currency.toUpperCase()) continue;
      final sc = score(r);
      final seen = best[pid];
      if (seen == null || sc > seen.$1) best[pid] = (sc, r);
      if (_id(r['product_package_mode']) case final pack?) {
        final perPack = byPacking[pid] ??= {};
        final had = perPack[pack];
        if (had == null || sc > had.$1) perPack[pack] = (sc, _num(r['new_price']));
      }
    }
    developer.log(
      'Approved prices: ${best.length} products for ${customer.name} (unit $unitId, $customerType, term $paymentTermId, $currency)',
      name: 'odoo',
    );
    return {
      for (final e in best.entries)
        e.key: ApprovedPrice(
          productId: e.key,
          price: _num(e.value.$2['new_price']),
          maxDiscount: _num(e.value.$2['discount']),
          commissionPerUnit: _num(e.value.$2['commission_per_unit']),
          forCustomer: _id(e.value.$2['partner_id']) == customer.id,
          approvedOn: _date(e.value.$2['approve_price_date']),
          packingPrices: {
            for (final p in (byPacking[e.key] ?? const <int, (int, double)>{}).entries) p.key: p.value.$2,
          },
        ),
    };
  });

  // --- One line's onchange (as the web's line editing) ----------------------------------------

  @override
  Future<LineChange?> lineChange({
    required OrderHeader header,
    required OrderLineDraft line,
    required LineField changed,
  }) async {
    if (header.customer.isNone) return null;
    try {
      final schema = await _loadSchema();
      String? nameOf(LineFieldKey key) => schema.line(key)?.name;
      final names = <LineField, String?>{
        LineField.product: 'product_id',
        LineField.qty: 'product_uom_qty',
        LineField.price: 'price_unit',
        LineField.commissionPercent: nameOf(LineFieldKey.commissionPercent),
        LineField.commissionUnit: nameOf(LineFieldKey.commissionUnit),
        LineField.discAmount: nameOf(LineFieldKey.discAmount),
        LineField.finalDisc: nameOf(LineFieldKey.finalDisc),
        LineField.packing: nameOf(LineFieldKey.packing),
      };
      final changedName = names[changed];
      if (changedName == null) return null;

      // The order, as the web sends it with a line: under the line's order_id.
      final parent = <String, dynamic>{
        'partner_id': header.customer.id,
        if (header.pricelist case final p?) 'pricelist_id': p.id,
        if (header.paymentTerm case final t? when schema.hasOrder('payment_term_id')) 'payment_term_id': t.id,
        ..._customOrderValues(schema, header),
      };
      await _fillFromChannel(schema, parent);
      final picking = changed == LineField.product;
      final values = <String, dynamic>{
        'order_id': parent,
        'product_id': line.product.id,
        'product_uom_qty': line.qty > 0 ? line.qty : 1,
        // A product just picked: Odoo fills its price, as when picked on the web.
        if (!picking) 'price_unit': line.unitPrice,
        if (!picking) ...{
          if (names[LineField.commissionPercent] case final n?) n: line.commissionPercent,
          if (names[LineField.commissionUnit] case final n?) n: line.commissionUnit,
          if (names[LineField.discAmount] case final n?) n: line.discAmount,
          if (names[LineField.finalDisc] case final n?) n: line.finalDisc,
        },
        if (names[LineField.packing] case final n? when line.packing != null) n: line.packing!.id,
      };
      final lineModelFields = await _fields('sale.order.line');
      final checks = [
        for (final f in const ['commission_price_validation', 'unit_price_validation'])
          if (lineModelFields.containsKey(f)) f,
      ];
      final spec = <String, dynamic>{
        for (final n in names.values) ?n: <String, dynamic>{},
        'product_id': <String, dynamic>{},
        for (final f in checks) f: <String, dynamic>{},
      };
      final result = await _odoo.call(
        'sale.order.line',
        'onchange',
        params: {
          'values': values,
          'field_names': [changedName],
          'fields_spec': spec,
        },
      );
      final value = result is Map && result['value'] is Map ? result['value'] as Map : const {};
      final warning = result is Map && result['warning'] is Map ? result['warning'] as Map : null;
      double? numOf(String? n) => n != null && value[n] is num ? (value[n] as num).toDouble() : null;
      int? idOf(String? n) => switch (n == null ? null : value[n]) {
        final int id => id,
        [final int id, ...] => id,
        {'id': final int id} => id,
        _ => null,
      };
      final change = LineChange(
        values: OdooLineValues(
          price: numOf('price_unit'),
          commissionPercent: numOf(names[LineField.commissionPercent]),
          commissionUnit: numOf(names[LineField.commissionUnit]),
          discAmount: numOf(names[LineField.discAmount]),
          finalDisc: numOf(names[LineField.finalDisc]),
          packingId: idOf(names[LineField.packing]),
        ),
        warningTitle: warning == null ? null : _str(warning['title']),
        warningMessage: warning == null ? null : _str(warning['message']),
        commissionOutOfRange: value['commission_price_validation'] == true,
        priceNotApproved: value['unit_price_validation'] == true,
      );
      developer.log(
        'Line onchange $changedName → ${value.keys.toList()}${change.hasWarning ? ' warning: ${change.warningMessage}' : ''}',
        name: 'odoo',
      );
      return change;
    } on OdooException catch (e) {
      // A refusal (UserError / ValidationError) is the web's error dialog too.
      if (OdooClient.isUnreachable(e) || e.status == 0) return null;
      developer.log('Line onchange refused: $e', name: 'odoo');
      return LineChange(values: const OdooLineValues(), warningTitle: '', warningMessage: e.message);
    } catch (e) {
      developer.log('Line onchange not answered: $e', name: 'odoo');
      return null;
    }
  }

  // --- The order's documents ------------------------------------------------------------------

  @override
  Future<Either<Failure, List<OrderDocument>>> orderDocuments(int id) => _guard('order documents', () async {
    final rows = await _odoo.searchRead(
      'ir.attachment',
      domain: [
        ['res_model', '=', 'sale.order'],
        ['res_id', '=', id],
      ],
      fields: await _existing('ir.attachment', const ['name', 'mimetype', 'file_size', 'create_date', 'create_uid']),
      order: 'create_date desc, id desc',
    );
    developer.log('${rows.length} document(s) on sale.order $id', name: 'odoo');
    return [
      for (final r in rows)
        OrderDocument(
          id: r['id'] as int,
          name: _str(r['name']).isEmpty ? '#${r['id']}' : _str(r['name']),
          mimetype: _str(r['mimetype']),
          size: (r['file_size'] as num?)?.toInt() ?? 0,
          at: DateTime.tryParse('${r['create_date']}Z'.replaceFirst(' ', 'T'))?.toLocal(),
          author: _name(r['create_uid']),
        ),
    ];
  });

  @override
  Future<Either<Failure, String>> documentFile(OrderDocument document) => _guard('document file', () async {
    final folder = Directory('${(await getTemporaryDirectory()).path}/order_documents');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final safe = document.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final file = File('${folder.path}/${document.id}_$safe');
    if (file.existsSync() && file.lengthSync() > 0) return file.path;
    final rows = await _odoo.read('ir.attachment', [document.id], fields: const ['datas']);
    final data = rows.isEmpty ? '' : _str(rows.first['datas']);
    if (data.isEmpty) throw StateError('Document ${document.id} has no content');
    await file.writeAsBytes(base64Decode(data), flush: true);
    return file.path;
  });

  // --- The order's log (chatter) --------------------------------------------------------------

  @override
  Future<Either<Failure, List<OrderMessage>>> orderLog(int id) => _guard('order log', () async {
    final messages = await _odoo.searchRead(
      'mail.message',
      domain: [
        ['model', '=', 'sale.order'],
        ['res_id', '=', id],
        [
          'message_type',
          'in',
          ['comment', 'notification', 'email'],
        ],
      ],
      fields: await _existing('mail.message', const [
        'date',
        'author_id',
        'body',
        'subtype_id',
        'tracking_value_ids',
        'is_internal',
        'message_type',
      ]),
      order: 'date desc, id desc',
      limit: 80,
    );
    // Tracked changes: field, old → new.
    final trackingIds = [
      for (final m in messages) ...[
        for (final t in (m['tracking_value_ids'] as List? ?? const []))
          if (t is int) t,
      ],
    ];
    final tracked = <int, String>{};
    if (trackingIds.isNotEmpty) {
      try {
        final fields = await _fields('mail.tracking.value');
        String valueOf(Map<String, dynamic> t, String side) {
          for (final kind in const ['char', 'float', 'integer', 'monetary', 'datetime']) {
            final v = t['${side}_value_$kind'];
            if (v != null && v != false && '$v'.isNotEmpty) return '$v';
          }
          return '—';
        }

        final rows = await _odoo.read(
          'mail.tracking.value',
          trackingIds,
          fields: [
            for (final f in fields.keys)
              if (f == 'field_id' || f == 'field_desc' || f.startsWith('old_value_') || f.startsWith('new_value_')) f,
          ],
        );
        for (final t in rows) {
          final label = _str(t['field_desc']).isNotEmpty ? _str(t['field_desc']) : _name(t['field_id']);
          tracked[t['id'] as int] = '$label: ${valueOf(t, 'old')} → ${valueOf(t, 'new')}';
        }
      } on OdooException catch (e) {
        if (OdooClient.isUnreachable(e)) rethrow;
        developer.log('Tracked changes not readable: $e', name: 'odoo');
      }
    }
    String plain(String html) => html
        .replaceAll(RegExp(r'<br\s*/?>|</p>|</li>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\n{2,}'), '\n')
        .trim();
    return [
      for (final m in messages)
        if (plain(_str(m['body'])).isNotEmpty || (m['tracking_value_ids'] as List? ?? const []).isNotEmpty)
          OrderMessage(
            at: _date(m['date']) ?? DateTime.now(),
            author: _name(m['author_id']),
            body: plain(_str(m['body'])),
            changes: [
              for (final t in (m['tracking_value_ids'] as List? ?? const []))
                if (tracked[t] case final c?) c,
            ],
            isNote: m['is_internal'] == true || _name(m['subtype_id']).toLowerCase().contains('note'),
          ),
    ];
  });

  // --- Discount wizards (as the web's Discount and Final Disc. buttons) ----------------------

  @override
  Future<Either<Failure, SalesOrderDetail>> applyOrderDiscount(int id, OrderDiscountKind kind, double value) =>
      _guard('discount', () async {
        const model = 'sale.order.discount';
        final type = switch (kind) {
          OrderDiscountKind.linePercent => 'sol_discount',
          OrderDiscountKind.orderPercent => 'so_discount',
          OrderDiscountKind.amount => 'amount',
        };
        final wizard = await _odoo.create(model, {
          'sale_order_id': id,
          'discount_type': type,
          if (kind == OrderDiscountKind.amount) 'discount_amount': value else 'discount_percentage': value / 100,
        });
        final method = await _findSubmitMethod(model, fallback: 'action_apply_discount');
        final result = await _odoo.call(model, method, ids: [wizard]);
        await _runWizard(result, depth: 1);
        developer.log('Discount $type $value applied on order $id ($method)', name: 'odoo');
        return _orderDetail(id);
      });

  @override
  Future<Either<Failure, SalesOrderDetail>> setFinalDiscount({
    required int orderId,
    required int lineId,
    required double amount,
  }) => _guard('final discount', () async {
    const model = 'sale.order.line.final.discount.wizard';
    final wizard = await _odoo.create(model, {'sale_order_line_id': lineId, 'disc_amount': amount});
    final method = await _findSubmitMethod(model, fallback: 'action_apply');
    final result = await _odoo.call(model, method, ids: [wizard]);
    await _runWizard(result, depth: 1);
    developer.log('Final discount $amount on line $lineId ($method)', name: 'odoo');
    return _orderDetail(orderId);
  });

  // --- Proforma invoices (PI) for L/C, TT and contract orders --------------------------------

  @override
  Future<Either<Failure, List<OrderOption>>> proformaInvoices(Customer customer) =>
      _guard('proforma invoices', () async {
        final fields = await _fields('proforma.invoice');
        if (fields.isEmpty) return <OrderOption>[];
        final rows = await _odoo.searchRead(
          'proforma.invoice',
          domain: [
            ['partner_id', '=', customer.id],
            if (fields.containsKey('state')) ['state', '=', 'confirm'],
          ],
          fields: await _existing('proforma.invoice', const ['name', 'invoice_date', 'total', 'currency_id', 'lc_id']),
          order: 'invoice_date desc, id desc',
          limit: 50,
        );
        return [
          for (final r in rows)
            OrderOption(
              id: r['id'] as int,
              name: [
                _str(r['name']),
                if (_str(r['invoice_date']).isNotEmpty) _str(r['invoice_date']),
                if (r['total'] is num) '${_name(r['currency_id'])} ${(r['total'] as num).toStringAsFixed(0)}',
                if (_name(r['lc_id']).isNotEmpty) 'LC ${_name(r['lc_id'])}',
              ].join(' · '),
            ),
        ];
      });
}
