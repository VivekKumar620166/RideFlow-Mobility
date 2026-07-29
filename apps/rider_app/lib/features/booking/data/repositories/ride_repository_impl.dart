import 'package:core_network/core_network.dart';
import '../../domain/entities/ride_landmark_entity.dart';
import '../../domain/repositories/ride_repository.dart';
import '../datasources/booking_local_ds.dart';
import '../datasources/booking_remote_ds.dart';

class RideRepositoryImpl implements RideRepository {
  final BookingLocalDataSource _local;
  final BookingRemoteDataSource _remote;

  RideRepositoryImpl({
    required BookingLocalDataSource local,
    required BookingRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<(RideLandmarkEntity pickup, RideLandmarkEntity dropoff)> loadDefaultRoute() async {
    final (pickup, dropoff) = _local.readDefaultRoute();
    return (pickup.toEntity(), dropoff.toEntity());
  }

  @override
  Future<RouteQuote> quoteRoute(GeoPoint pickup, GeoPoint dropoff) {
    return _remote.fetchRouteQuote(pickup, dropoff);
  }

  @override
  Future<void> saveCompletedRide(CompletedRideEntity ride) async {
    _local.appendCompletedRide(ride);
  }

  @override
  Future<List<CompletedRideEntity>> loadHistory() async {
    return _local.readCompletedRides();
  }
}
