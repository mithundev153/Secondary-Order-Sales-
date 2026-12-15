import 'dart:convert';

import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The new-order form's work in progress, kept on the phone per user (SharedPreferences), so a
/// call, a crash or closing the app loses nothing: the next "New order" offers to continue it.
/// One draft per user; saving or discarding the order clears it.
class OrderDraftStore {
  OrderDraftStore({required Future<int?> Function() currentUserId}) : _uid = currentUserId;

  final Future<int?> Function() _uid;
  static const _prefix = 'order.draft.';

  Future<String?> _key() async {
    final uid = await _uid();
    return uid == null ? null : '$_prefix$uid';
  }

  Future<Map<String, dynamic>?> load() async {
    final key = await _key();
    if (key == null) return null;
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      return data is Map<String, dynamic> ? data : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Map<String, dynamic> draft) async {
    final key = await _key();
    if (key != null) await (await SharedPreferences.getInstance()).setString(key, jsonEncode(draft));
  }

  Future<void> clear() async {
    final key = await _key();
    if (key != null) await (await SharedPreferences.getInstance()).remove(key);
  }

  // --- The form, as JSON ---------------------------------------------------------------------

  static Map<String, dynamic> encode(OrderHeader h, List<OrderLineDraft> lines, List<OrderAttachment> files) => {
    'savedAt': DateTime.now().toIso8601String(),
    'customer': _customerToJson(h.customer),
    'channel': h.salesChannel?.id,
    'type': h.type?.id,
    'pricelist': h.pricelist?.id,
    'deliveryMode': h.deliveryMode?.id,
    'operatingUnit': h.operatingUnit?.id,
    'paymentTerm': h.paymentTerm?.id,
    'invoiceAddress': h.invoiceAddress?.id,
    'deliveryAddress': h.deliveryAddress?.id,
    'region': h.region.name,
    'vat': h.vat?.name,
    'bond': h.bond?.name,
    'demo': h.demo,
    'expiration': h.expiration.toIso8601String(),
    'poReference': h.poReference,
    'poDate': h.poDate?.toIso8601String(),
    'note': h.note,
    'lines': [
      for (final line in lines)
        {
          'productId': line.product.id,
          'code': line.product.code,
          'name': line.product.name,
          'description': line.product.description,
          'uom': line.product.uom,
          'packing': line.packing?.name,
          'qty': line.qty,
          'unitPrice': line.unitPrice,
          'commissionPercent': line.commissionPercent,
          'commissionUnit': line.commissionUnit,
          'discAmount': line.discAmount,
          'finalDisc': line.finalDisc,
        },
    ],
    'attachments': [for (final f in files) f.toJson()],
  };

  static Map<String, dynamic> _customerToJson(Customer c) => {
    'id': c.id,
    'code': c.code,
    'name': c.name,
    'customerType': c.customerType,
    'balance': c.balance,
    'creditLimit': c.creditLimit,
    'phone': c.phone,
    'contactPerson': c.contactPerson,
    'salesChannelId': c.salesChannelId,
    'pricelistId': c.pricelistId,
    'paymentTermId': c.paymentTermId,
    'region': c.region.name,
    'functionalUnitIds': c.functionalUnitIds,
    'addresses': [
      for (final a in c.addresses) {'id': a.id, 'label': a.label, 'address': a.address},
    ],
  };

  static Customer customerOf(Map<String, dynamic> draft) {
    final c = draft['customer'] is Map ? draft['customer'] as Map : const {};
    num n(String k) => c[k] is num ? c[k] as num : 0;
    return Customer(
      id: n('id').toInt(),
      code: '${c['code'] ?? ''}',
      name: '${c['name'] ?? ''}',
      customerType: '${c['customerType'] ?? ''}',
      balance: n('balance').toDouble(),
      creditLimit: n('creditLimit').toDouble(),
      phone: '${c['phone'] ?? ''}',
      contactPerson: '${c['contactPerson'] ?? ''}',
      salesChannelId: n('salesChannelId').toInt(),
      pricelistId: n('pricelistId').toInt(),
      paymentTermId: n('paymentTermId').toInt(),
      region: RegionType.values.where((r) => r.name == c['region']).firstOrNull ?? RegionType.local,
      functionalUnitIds: [if (c['functionalUnitIds'] is List) for (final id in c['functionalUnitIds'] as List) if (id is int) id],
      addresses: [
        if (c['addresses'] is List)
          for (final a in c['addresses'] as List)
            if (a is Map) CustomerAddress(id: (a['id'] as num).toInt(), label: '${a['label']}', address: '${a['address']}'),
      ],
    );
  }
}
