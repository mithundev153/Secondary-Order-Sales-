import 'package:equatable/equatable.dart';

class LeaveType extends Equatable {
  final int id;
  final String name;

  const LeaveType({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
