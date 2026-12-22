/// Finds, on the server's own models, the fields the order form fills in.
///
/// The standard sale fields (partner, pricelist, payment terms…) have fixed names. The ones the
/// web adds — sales channel, type, VAT / bonded, demo SO, operating unit, region, PO date, packing
/// unit, commission, the discounts, the acceptance note — are custom, and their technical names
/// differ from database to database. So each is looked up in `fields_get` by the label the web
/// shows (e.g. "Is VAT Applicable"), then by the technical names such fields usually get. A field
/// that isn't found is simply left out of what the app reads and writes.
library;

class OdooField {
  final String name;
  final String label;
  final String type;
  final String? relation;
  final bool required;
  final bool readonly;
  final List<(String, String)> selection;

  const OdooField({
    required this.name,
    required this.label,
    required this.type,
    this.relation,
    this.required = false,
    this.readonly = false,
    this.selection = const [],
  });

  bool get isMany2one => type == 'many2one';
  bool get isSelection => type == 'selection';
  bool get isBoolean => type == 'boolean';

  factory OdooField.from(String name, Map<String, dynamic> info) => OdooField(
    name: name,
    label: '${info['string'] ?? ''}',
    type: '${info['type'] ?? ''}',
    relation: info['relation'] as String?,
    required: info['required'] == true,
    readonly: info['readonly'] == true,
    selection: [
      if (info['selection'] case final List<dynamic> pairs)
        for (final pair in pairs)
          if (pair is List && pair.length >= 2) ('${pair[0]}', '${pair[1]}'),
    ],
  );
}

/// The order's fields the app knows how to fill.
enum OrderFieldKey {
  salesChannel,
  type,
  deliveryMode,
  vat,
  bond,
  demo,
  operatingUnit,
  region,
  poReference,
  poDate,
  acceptanceNote,
  approvalDate,
  daStatus,
  piReference,
  functionalUnit,
  customerType,
  salesType,
  warehouse,
}

/// A line's fields the app knows how to fill.
enum LineFieldKey { uom, packing, commissionPercent, commissionUnit, discAmount, finalDisc }

class SaleOrderSchema {
  SaleOrderSchema({required Map<String, Map<String, dynamic>> order, required Map<String, Map<String, dynamic>> line})
    : orderFields = {for (final e in order.entries) e.key: OdooField.from(e.key, e.value)},
      lineFields = {for (final e in line.entries) e.key: OdooField.from(e.key, e.value)} {
    for (final key in OrderFieldKey.values) {
      final (labels, names, types) = _orderHints[key]!;
      final byModel = _byRelation(orderFields, _orderRelations[key] ?? const []);
      if (byModel ?? _find(orderFields, labels, names, types) case final field?) _order[key] = field;
    }
    for (final key in LineFieldKey.values) {
      final (labels, names, types) = _lineHints[key]!;
      if (_find(lineFields, labels, names, types) case final field?) _line[key] = field;
    }
  }

  final Map<String, OdooField> orderFields;
  final Map<String, OdooField> lineFields;

  final Map<OrderFieldKey, OdooField> _order = {};
  final Map<LineFieldKey, OdooField> _line = {};

  OdooField? order(OrderFieldKey key) => _order[key];
  OdooField? line(LineFieldKey key) => _line[key];

  bool hasOrder(String name) => orderFields.containsKey(name);
  bool hasLine(String name) => lineFields.containsKey(name);

  /// `state`'s values, e.g. draft → Quotation / Draft, sale → Sales Order / Approved.
  List<(String, String)> get states => orderFields['state']?.selection ?? const [];

  /// Of [wanted], the order fields this server has.
  List<String> existingOrder(Iterable<String> wanted) => [
    for (final f in wanted)
      if (orderFields.containsKey(f)) f,
  ];

  /// Of [wanted], the line fields this server has.
  List<String> existingLine(Iterable<String> wanted) => [
    for (final f in wanted)
      if (lineFields.containsKey(f)) f,
  ];

  /// What the app found, for the log: e.g. `salesChannel → x_sales_channel_id`.
  String describe() => [
    for (final e in _order.entries) '${e.key.name} → ${e.value.name}',
    for (final e in _line.entries) 'line.${e.key.name} → ${e.value.name}',
  ].join(', ');

  /// Required order fields (not read-only) that [values] and [defaults] leave empty: what Odoo
  /// will refuse the order for.
  List<OdooField> missingRequired(Map<String, dynamic> values, Map<String, dynamic> defaults) => [
    for (final f in orderFields.values)
      if (f.required && !f.readonly && !values.containsKey(f.name) && !_set(defaults[f.name])) f,
  ];

  static bool _set(dynamic v) => v != null && v != false && v != '';

  /// The many2one pointing at one of [models] — exact, whatever the field is called.
  static OdooField? _byRelation(Map<String, OdooField> fields, List<String> models) {
    for (final model in models) {
      final hits = fields.values.where((f) => f.isMany2one && f.relation == model).toList();
      if (hits.isNotEmpty) return hits.firstWhere((f) => !f.readonly, orElse: () => hits.first);
    }
    return null;
  }

  /// The server's own models behind some choices (seen on its /doc page).
  static const Map<OrderFieldKey, List<String>> _orderRelations = {
    OrderFieldKey.salesChannel: ['sale.order.channel'],
    OrderFieldKey.type: ['sale.order.type'],
    OrderFieldKey.functionalUnit: ['res.branch'],
  };

  static String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9%]'), '');

  /// By label first (exactly, ignoring case and punctuation), then by technical name; only fields of
  /// one of [types] when given.
  static OdooField? _find(Map<String, OdooField> fields, List<String> labels, List<String> names, Set<String> types) {
    bool fits(OdooField f) => types.isEmpty || types.contains(f.type);
    // Labels in order of preference: "Packing Unit" wins over a standard "Packaging" field.
    for (final label in labels) {
      final want = _norm(label);
      for (final f in fields.values) {
        if (fits(f) && _norm(f.label) == want) return f;
      }
    }
    for (final name in names) {
      final f = fields[name];
      if (f != null && fits(f)) return f;
    }
    return null;
  }

  static const _choice = {'many2one', 'selection'};
  static const _flag = {'boolean', 'selection'};
  static const _number = {'float', 'monetary', 'integer'};

  static const Map<OrderFieldKey, (List<String>, List<String>, Set<String>)> _orderHints = {
    OrderFieldKey.salesChannel: (
      ['Sales Channel', 'Sale Channel'],
      ['sales_channel_id', 'sale_channel_id', 'channel_id', 'x_sales_channel_id', 'team_id'],
      _choice,
    ),
    OrderFieldKey.type: (
      ['Type', 'Order Type', 'Sale Type', 'SO Type', 'Sales Type'],
      ['order_type_id', 'sale_type_id', 'so_type_id', 'type_id', 'order_type', 'sale_type', 'x_order_type_id'],
      _choice,
    ),
    OrderFieldKey.deliveryMode: (
      ['Delivery Mode', 'Delivery Method'],
      ['delivery_mode_id', 'delivery_mode', 'x_delivery_mode_id', 'carrier_id'],
      _choice,
    ),
    OrderFieldKey.vat: (
      ['Is VAT Applicable', 'VAT Applicable', 'Is Vat Applicable', 'VAT Type'],
      ['vat_mode', 'is_vat_applicable', 'vat_applicable', 'vat_type', 'x_is_vat_applicable'],
      _flag,
    ),
    OrderFieldKey.bond: (
      ['Is Bonded Applicable', 'Bonded Applicable', 'Is Bonded', 'Bonded Type'],
      [
        'bonded_mode',
        'is_bonded_applicable',
        'bonded_applicable',
        'bonded_type',
        'is_bonded',
        'x_is_bonded_applicable',
      ],
      _flag,
    ),
    OrderFieldKey.demo: (
      ['Demo SO', 'Demo', 'Is Demo'],
      ['demo_so', 'is_demo', 'is_demo_so', 'x_demo_so'],
      {'boolean'},
    ),
    OrderFieldKey.operatingUnit: (['Operating Unit'], ['operating_unit_id', 'x_operating_unit_id'], _choice),
    OrderFieldKey.region: (['Region Type', 'Region'], ['region_type', 'x_region_type'], _flag),
    OrderFieldKey.poReference: (
      ['PO/Reference', 'PO Reference', 'Customer Reference'],
      ['po_ref', 'po_reference', 'x_po_reference', 'client_order_ref'],
      {'char'},
    ),
    OrderFieldKey.poDate: (['PO Date'], ['po_date', 'x_po_date'], {'date', 'datetime'}),
    OrderFieldKey.approvalDate: (
      ['Approval Date', 'Approved Date', 'Approved On', 'Hos Approval Date'],
      ['hos_approval_date', 'approval_date', 'approved_date', 'date_approve', 'x_approval_date'],
      {'date', 'datetime'},
    ),
    OrderFieldKey.daStatus: (
      ['DA Status', 'Delivery Authorization Status', 'DA State'],
      ['da_state', 'da_status', 'delivery_authorization_status', 'x_da_status'],
      {'selection'},
    ),
    OrderFieldKey.piReference: (
      ['PI Ref. No.', 'PI Ref No', 'PI Reference', 'PI No'],
      ['pi_ref_no', 'pi_ref', 'pi_reference', 'pi_id', 'x_pi_ref'],
      {'char', 'many2one'},
    ),
    OrderFieldKey.functionalUnit: (
      ['Functional Unit'],
      ['branch_id', 'functional_unit', 'functional_unit_id'],
      {'many2one'},
    ),
    OrderFieldKey.salesType: (['Sales Type'], ['credit_sales_or_lc', 'sales_type'], {'selection'}),
    OrderFieldKey.warehouse: (['Warehouse'], ['warehouse_id'], {'many2one'}),
    OrderFieldKey.customerType: (['Customer Type'], ['customer_type', 'customer_type_id'], _choice),
    OrderFieldKey.acceptanceNote: (
      ['Approval Causes', 'Acceptance', 'Acceptance Note', 'Acceptance Message', 'Acceptance Causes'],
      ['comment', 'acceptance_message', 'acceptance_note', 'acceptance_reason', 'x_acceptance_message'],
      {'text', 'html', 'char'},
    ),
  };

  static const Map<LineFieldKey, (List<String>, List<String>, Set<String>)> _lineHints = {
    LineFieldKey.uom: (['Unit of Measure', 'UoM'], ['product_uom_id', 'product_uom'], {'many2one'}),
    LineFieldKey.packing: (
      ['Packing Unit', 'Packing', 'Packaging'],
      ['product_package_mode', 'packing_unit_id', 'x_packing_unit_id', 'product_packaging_id'],
      {'many2one'},
    ),
    LineFieldKey.commissionPercent: (
      ['Commission(%)', 'Commission (%)', 'Commission %', 'Commission Percent'],
      ['commission_percent', 'commission_per', 'commission_percentage', 'x_commission_percent'],
      _number,
    ),
    LineFieldKey.commissionUnit: (
      ['Commission Unit', 'Commission Per Unit'],
      ['commission_unit', 'commission_per_unit', 'x_commission_unit'],
      _number,
    ),
    LineFieldKey.discAmount: (
      ['Disc. Amount', 'Discount Amount', 'Disc Amount'],
      ['disc_amount', 'discount_amount', 'x_disc_amount'],
      _number,
    ),
    LineFieldKey.finalDisc: (
      ['Final Disc.', 'Final Discount', 'Final Disc'],
      ['final_disc', 'final_discount', 'x_final_disc'],
      _number,
    ),
  };
}
