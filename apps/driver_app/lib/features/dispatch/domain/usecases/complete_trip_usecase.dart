import '../entities/dispatch_entity.dart';
import '../repositories/dispatch_repository.dart';

class CompleteTripUseCase {
  final DispatchRepository _repository;

  const CompleteTripUseCase(this._repository);

  Future<DriverEarningsSummaryEntity> call(IncomingDispatchEntity trip) =>
      _repository.recordCompletedTrip(trip);
}
