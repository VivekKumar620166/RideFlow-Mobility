import '../entities/payout_entry_entity.dart';

abstract class EarningsRepository {
  Future<List<PayoutEntryEntity>> loadLedger();
  Future<List<PayoutEntryEntity>> recordTripPayout({
    required String rideId,
    required String routeLabel,
    required double grossInr,
  });
  Future<double> loadWithdrawnTotal();
  Future<double> withdrawAllAvailable(double amountInr);
}
