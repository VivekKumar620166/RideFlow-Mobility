import '../../domain/entities/dispatch_entity.dart';

abstract class DispatchLocalDataSource {
  DriverEarningsSummaryEntity addTripPayout(double payoutInr);
  DriverEarningsSummaryEntity readSummary();
}

class InMemoryDispatchLocalDataSource implements DispatchLocalDataSource {
  double _earnings = 0.0;
  int _rides = 0;

  @override
  DriverEarningsSummaryEntity addTripPayout(double payoutInr) {
    _earnings += payoutInr;
    _rides += 1;
    return readSummary();
  }

  @override
  DriverEarningsSummaryEntity readSummary() => DriverEarningsSummaryEntity(
        todayEarningsInr: _earnings,
        completedRides: _rides,
      );
}
