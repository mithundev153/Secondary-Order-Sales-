import 'package:equatable/equatable.dart';

class StatusObject extends Equatable {
  final String label;
  final String value;

  const StatusObject({
    required this.label,
    required this.value,
  });

  @override
  List<Object?> get props => [label, value];
}
