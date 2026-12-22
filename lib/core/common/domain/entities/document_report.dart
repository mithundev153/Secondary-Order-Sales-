import 'package:equatable/equatable.dart';

/// A printable document the server renders for a record — a settlement's cash memo, a purchase
/// order, a goods receipt's picking operations, a sale order, a delivery slip — downloaded as a
/// PDF and shown in the common reports sheet.
class DocumentReportEntity extends Equatable {
  /// The server's key for the report, e.g. `cash-memo`, `purchase-order` or `delivery-slip`. It
  /// names the report in its download path.
  final String type;

  /// What the server calls the report, e.g. "Delivery Slip".
  final String name;

  /// The name to save the file under, e.g. "Order - ORD-309-0462.pdf".
  final String filename;

  const DocumentReportEntity({required this.type, required this.name, required this.filename});

  @override
  List<Object?> get props => [type, name, filename];
}
