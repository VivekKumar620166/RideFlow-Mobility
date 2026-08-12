import '../../domain/entities/payout_entry_entity.dart';

class PayoutEntryModel {
  final String rideId;
  final String routeLabel;
  final double grossInr;
  final double commissionInr;
  final double netInr;
  final DateTime recordedAt;

  const PayoutEntryModel({
    required this.rideId,
    required this.routeLabel,
    required this.grossInr,
    required this.commissionInr,
    required this.netInr,
    required this.recordedAt,
  });

  PayoutEntryEntity toEntity() => PayoutEntryEntity(
        rideId: rideId,
        routeLabel: routeLabel,
        grossInr: grossInr,
        commissionInr: commissionInr,
        netInr: netInr,
        recordedAt: recordedAt,
      );
}
