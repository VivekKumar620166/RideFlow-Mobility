import 'package:core_network/core_network.dart';
import '../repositories/ride_repository.dart';

class QuoteRideRouteUseCase {
  final RideRepository _repository;

  const QuoteRideRouteUseCase(this._repository);

  Future<RouteQuote> call(GeoPoint pickup, GeoPoint dropoff) =>
      _repository.quoteRoute(pickup, dropoff);
}
