import 'package:core_network/core_network.dart';
import 'package:equatable/equatable.dart';

class RideLandmarkEntity extends Equatable {
  final String name;
  final GeoPoint point;

  const RideLandmarkEntity({required this.name, required this.point});

  @override
  List<Object?> get props => [name, point];
}

class CompletedRideEntity extends Equatable {
  final String routeLabel;
  final double fareInr;
  final int durationMinutes;
  final int ratingStars;

  const CompletedRideEntity({
    required this.routeLabel,
    required this.fareInr,
    required this.durationMinutes,
    this.ratingStars = 5,
  });

  CompletedRideEntity copyWith({int? ratingStars}) => CompletedRideEntity(
        routeLabel: routeLabel,
        fareInr: fareInr,
        durationMinutes: durationMinutes,
        ratingStars: ratingStars ?? this.ratingStars,
      );

  @override
  List<Object?> get props => [routeLabel, fareInr, durationMinutes, ratingStars];
}
