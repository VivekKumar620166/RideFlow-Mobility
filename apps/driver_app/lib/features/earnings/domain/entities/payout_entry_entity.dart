import 'package:equatable/equatable.dart';

class PayoutEntryEntity extends Equatable {
  final String rideId;
  final String routeLabel;
  final double grossInr;
  final double commissionInr;
  final double netInr;
  final DateTime recordedAt;

  const PayoutEntryEntity({
    required this.rideId,
    required this.routeLabel,
    required this.grossInr,
    required this.commissionInr,
    required this.netInr,
    required this.recordedAt,
  });

  @override
  List<Object?> get props => [rideId, routeLabel, grossInr, commissionInr, netInr, recordedAt];
}
