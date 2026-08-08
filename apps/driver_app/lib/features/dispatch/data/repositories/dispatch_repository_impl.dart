import '../../domain/entities/dispatch_entity.dart';
import '../../domain/repositories/dispatch_repository.dart';
import '../datasources/dispatch_local_ds.dart';
import '../datasources/dispatch_remote_ds.dart';

class DispatchRepositoryImpl implements DispatchRepository {
  final DispatchLocalDataSource _local;
  final DispatchRemoteDataSource _remote;

  DispatchRepositoryImpl({
    required DispatchLocalDataSource local,
    required DispatchRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<IncomingDispatchEntity> fetchSampleOffer() async {
    final model = await _remote.fetchIncomingOffer();
    return model.toEntity();
  }

  @override
  Future<DriverEarningsSummaryEntity> recordCompletedTrip(IncomingDispatchEntity trip) async {
    return _local.addTripPayout(trip.payoutInr);
  }

  @override
  Future<DriverEarningsSummaryEntity> loadEarningsSummary() async {
    return _local.readSummary();
  }
}
