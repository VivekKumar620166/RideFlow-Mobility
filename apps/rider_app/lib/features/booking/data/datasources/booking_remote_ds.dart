import 'package:core_network/core_network.dart';

abstract class BookingRemoteDataSource {
  Future<RouteQuote> fetchRouteQuote(GeoPoint pickup, GeoPoint dropoff);
}

class OsrmBookingRemoteDataSource implements BookingRemoteDataSource {
  final OsrmRouteClient _routeClient;

  OsrmBookingRemoteDataSource({required OsrmRouteClient routeClient})
      : _routeClient = routeClient;

  @override
  Future<RouteQuote> fetchRouteQuote(GeoPoint pickup, GeoPoint dropoff) {
    return _routeClient.fetchRouteQuote(pickup: pickup, dropoff: dropoff);
  }
}
