import '../../../../core/constants/rider_strings.dart';
import '../../domain/entities/ride_landmark_entity.dart';
import '../models/ride_landmark_model.dart';

abstract class BookingLocalDataSource {
  (RideLandmarkModel pickup, RideLandmarkModel dropoff) readDefaultRoute();
  void appendCompletedRide(CompletedRideEntity ride);
  List<CompletedRideEntity> readCompletedRides();
}

class InMemoryBookingLocalDataSource implements BookingLocalDataSource {
  final List<CompletedRideEntity> _history = [];

  @override
  (RideLandmarkModel pickup, RideLandmarkModel dropoff) readDefaultRoute() => (
        RideLandmarkModel(
          name: RiderRoutePresets.defaultPickupName,
          latitude: RiderRoutePresets.defaultPickupPoint.latitude,
          longitude: RiderRoutePresets.defaultPickupPoint.longitude,
        ),
        RideLandmarkModel(
          name: RiderRoutePresets.defaultDropoffName,
          latitude: RiderRoutePresets.defaultDropoffPoint.latitude,
          longitude: RiderRoutePresets.defaultDropoffPoint.longitude,
        ),
      );

  @override
  void appendCompletedRide(CompletedRideEntity ride) {
    _history.insert(0, ride);
  }

  @override
  List<CompletedRideEntity> readCompletedRides() => List.unmodifiable(_history);
}
