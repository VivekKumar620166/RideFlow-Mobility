import 'package:core_network/core_network.dart';
import '../../domain/entities/ride_landmark_entity.dart';

class RideLandmarkModel {
  final String name;
  final double latitude;
  final double longitude;

  const RideLandmarkModel({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  RideLandmarkEntity toEntity() => RideLandmarkEntity(
        name: name,
        point: GeoPoint(latitude, longitude),
      );
}
