import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// What the profile can say about the signed-in user's job in Odoo.
enum ProfileRole {
  salesperson,
  teamLead,
  salesManager,
  zonalManager,
  divisionalManager;

  /// Approves other people's orders: sees the approvals card and the badges.
  bool get approves => this != salesperson;

  /// Leads salespeople in a zone or division (the zone dashboard, My team).
  bool get leadsArea => this == zonalManager || this == divisionalManager;
}

/// The signed-in user as Odoo knows them.
class UserProfile extends Equatable {
  final int id;
  final String name;
  final String login;
  final String email;
  final String phone;
  final String mobile;

  /// Their Odoo photo (128 px), when they have one.
  final Uint8List? photo;
  final String company;
  final String salesTeam;
  final String jobTitle;
  final List<String> functionalUnits;
  final List<String> operatingUnits;
  final ProfileRole role;

  /// Whether this Odoo keeps a separate mobile number (newer versions keep only "Phone").
  final bool hasMobile;

  const UserProfile({
    required this.id,
    required this.name,
    required this.login,
    this.email = '',
    this.phone = '',
    this.mobile = '',
    this.photo,
    this.company = '',
    this.salesTeam = '',
    this.jobTitle = '',
    this.functionalUnits = const [],
    this.operatingUnits = const [],
    this.role = ProfileRole.salesperson,
    this.hasMobile = true,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    login,
    email,
    phone,
    mobile,
    photo,
    company,
    salesTeam,
    jobTitle,
    functionalUnits,
    operatingUnits,
    role,
    hasMobile,
  ];
}
