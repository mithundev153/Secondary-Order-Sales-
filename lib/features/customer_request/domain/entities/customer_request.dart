import 'package:equatable/equatable.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';

/// A choice on the request form: a functional unit (Thinner, Adhesive…) or a customer type
/// (Corporate, Retail).
class RequestChoice extends Equatable {
  final int id;
  final String name;

  const RequestChoice({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

/// What the request form offers, as this Odoo has it. An empty list: the server has no such field,
/// and the form leaves it out.
class CustomerRequestOptions extends Equatable {
  final List<RequestChoice> functionalUnits;
  final List<RequestChoice> customerTypes;

  const CustomerRequestOptions({this.functionalUnits = const [], this.customerTypes = const []});

  @override
  List<Object?> get props => [functionalUnits, customerTypes];
}

/// A new customer a salesperson asks for. It goes to Odoo archived, tagged "App request"; it can
/// be ordered for once an admin approves it (un-archives it).
class CustomerRequest extends Equatable {
  /// The shop's or company's name.
  final String name;
  final String contactPerson;
  final String mobile;
  final String phone;
  final String email;
  final String street;
  final String city;
  final List<int> functionalUnitIds;
  final int? customerTypeId;
  final String note;

  /// A photo of the shop, saved as the customer's picture.
  final OrderAttachment? photo;

  /// Trade licence, NID, TIN… attached to the customer.
  final List<OrderAttachment> documents;

  const CustomerRequest({
    required this.name,
    this.contactPerson = '',
    required this.mobile,
    this.phone = '',
    this.email = '',
    required this.street,
    required this.city,
    this.functionalUnitIds = const [],
    this.customerTypeId,
    this.note = '',
    this.photo,
    this.documents = const [],
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'contactPerson': contactPerson,
    'mobile': mobile,
    'phone': phone,
    'email': email,
    'street': street,
    'city': city,
    'functionalUnitIds': functionalUnitIds,
    'customerTypeId': customerTypeId,
    'note': note,
    if (photo case final p?) 'photo': p.toJson(),
    'documents': [for (final d in documents) d.toJson()],
  };

  static CustomerRequest fromJson(Map<dynamic, dynamic> j) => CustomerRequest(
    name: '${j['name'] ?? ''}',
    contactPerson: '${j['contactPerson'] ?? ''}',
    mobile: '${j['mobile'] ?? ''}',
    phone: '${j['phone'] ?? ''}',
    email: '${j['email'] ?? ''}',
    street: '${j['street'] ?? ''}',
    city: '${j['city'] ?? ''}',
    functionalUnitIds: [for (final id in (j['functionalUnitIds'] as List? ?? const [])) if (id is int) id],
    customerTypeId: j['customerTypeId'] is int ? j['customerTypeId'] as int : null,
    note: '${j['note'] ?? ''}',
    photo: j['photo'] is Map ? OrderAttachment.fromJson(j['photo'] as Map) : null,
    documents: [
      for (final d in (j['documents'] as List? ?? const []))
        if (d is Map) OrderAttachment.fromJson(d),
    ],
  );

  @override
  List<Object?> get props => [
    name,
    contactPerson,
    mobile,
    phone,
    email,
    street,
    city,
    functionalUnitIds,
    customerTypeId,
    note,
    photo,
    documents,
  ];
}

/// Where a request stands.
enum CustomerRequestStatus {
  /// Made offline; goes to Odoo when the phone is online.
  onPhone,

  /// In Odoo, waiting for an admin.
  pending,

  /// The admin un-archived it: a customer now.
  approved,

  /// The admin tagged it "App request: rejected".
  rejected,
}

/// One of the user's requests, for the "My customer requests" list.
class RequestedCustomer extends Equatable {
  /// The res.partner id; negative for one still on the phone.
  final int id;
  final String name;
  final String code;
  final String mobile;
  final String address;
  final DateTime date;
  final CustomerRequestStatus status;

  const RequestedCustomer({
    required this.id,
    required this.name,
    this.code = '',
    this.mobile = '',
    this.address = '',
    required this.date,
    required this.status,
  });

  @override
  List<Object?> get props => [id, name, code, mobile, address, date, status];
}

/// A customer already in Odoo with the same mobile or name.
class SimilarCustomer extends Equatable {
  final String name;
  final String code;
  final String mobile;
  final String salesperson;

  /// Archived: another request still waiting, or a closed customer.
  final bool archived;

  const SimilarCustomer({
    required this.name,
    this.code = '',
    this.mobile = '',
    this.salesperson = '',
    this.archived = false,
  });

  @override
  List<Object?> get props => [name, code, mobile, salesperson, archived];
}

/// How a request was sent.
enum CustomerRequestSent {
  /// In Odoo now, waiting for approval.
  sent,

  /// Offline: kept on the phone, sent when online.
  onPhone,
}
