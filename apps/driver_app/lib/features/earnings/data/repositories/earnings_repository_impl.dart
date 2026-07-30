import '../../../../core/constants/driver_strings.dart';
import '../../domain/entities/payout_entry_entity.dart';
import '../../domain/repositories/earnings_repository.dart';
import '../datasources/earnings_local_ds.dart';
import '../models/payout_entry_model.dart';

class EarningsRepositoryImpl implements EarningsRepository {
  final EarningsLocalDataSource _local;

  EarningsRepositoryImpl(this._local);

  @override
  Future<List<PayoutEntryEntity>> loadLedger() async {
    return _local.readEntries().map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<PayoutEntryEntity>> recordTripPayout({
    required String rideId,
    required String routeLabel,
    required double grossInr,
  }) async {
    final fee = (grossInr * DriverStrings.platformFeeRate * 100).roundToDouble() / 100;
    final net = grossInr - fee;
    _local.appendEntry(
      PayoutEntryModel(
        rideId: rideId,
        routeLabel: routeLabel,
        grossInr: grossInr,
        commissionInr: fee,
        netInr: net,
        recordedAt: DateTime.now(),
      ),
    );
    return loadLedger();
  }

  @override
  Future<double> loadWithdrawnTotal() async => _local.readWithdrawnInr();

  @override
  Future<double> withdrawAllAvailable(double amountInr) async {
    _local.addWithdrawnInr(amountInr);
    return _local.readWithdrawnInr();
  }
}
