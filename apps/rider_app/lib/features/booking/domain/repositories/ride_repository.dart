import 'package:core_network/core_network.dart';
import '../entities/ride_landmark_entity.dart';

abstract class RideRepository {
  Future<(RideLandmarkEntity pickup, RideLandmarkEntity dropoff)> loadDefaultRoute();
  Future<RouteQuote> quoteRoute(GeoPoint pickup, GeoPoint dropoff);
  Future<void> saveCompletedRide(CompletedRideEntity ride);
  Future<List<CompletedRideEntity>> loadHistory();
}
