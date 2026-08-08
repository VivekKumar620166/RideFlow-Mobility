import '../entities/dispatch_entity.dart';

abstract class DispatchRepository {
  Future<IncomingDispatchEntity> fetchSampleOffer();
  Future<DriverEarningsSummaryEntity> recordCompletedTrip(IncomingDispatchEntity trip);
  Future<DriverEarningsSummaryEntity> loadEarningsSummary();
}
