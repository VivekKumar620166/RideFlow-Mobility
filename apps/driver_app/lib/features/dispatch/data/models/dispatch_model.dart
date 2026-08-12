import '../../domain/entities/dispatch_entity.dart';

class IncomingDispatchModel {
  final String rideId;
  final String pickupLabel;
  final String dropoffLabel;
  final double payoutInr;

  const IncomingDispatchModel({
    required this.rideId,
    required this.pickupLabel,
    required this.dropoffLabel,
    required this.payoutInr,
  });

  IncomingDispatchEntity toEntity() => IncomingDispatchEntity(
        rideId: rideId,
        pickupLabel: pickupLabel,
        dropoffLabel: dropoffLabel,
        payoutInr: payoutInr,
      );
}
