import 'package:equatable/equatable.dart';

class IncomingDispatchEntity extends Equatable {
  final String rideId;
  final String pickupLabel;
  final String dropoffLabel;
  final double payoutInr;

  const IncomingDispatchEntity({
    required this.rideId,
    required this.pickupLabel,
    required this.dropoffLabel,
    required this.payoutInr,
  });

  @override
  List<Object?> get props => [rideId, pickupLabel, dropoffLabel, payoutInr];
}

class DriverEarningsSummaryEntity extends Equatable {
  final double todayEarningsInr;
  final int completedRides;

  const DriverEarningsSummaryEntity({
    required this.todayEarningsInr,
    required this.completedRides,
  });

  @override
  List<Object?> get props => [todayEarningsInr, completedRides];
}
