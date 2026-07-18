import 'dart:math' as math;
import 'package:core_network/core_network.dart';
import 'package:equatable/equatable.dart';

class LocationFix extends Equatable {
  final GeoPoint point;
  final double bearingDeg;
  final bool isMockProvider;
  final DateTime recordedAt;

  const LocationFix({
    required this.point,
    required this.bearingDeg,
    required this.isMockProvider,
    required this.recordedAt,
  });

  @override
  List<Object?> get props => [point, bearingDeg, isMockProvider, recordedAt];
}

class LocationGuard {
  static const double maxRealisticRoadSpeedKmh = 180.0;

  static double calculateBearingDeg(GeoPoint from, GeoPoint to) {
    final lat1 = _rad(from.latitude);
    final lat2 = _rad(to.latitude);
    final dLon = _rad(to.longitude - from.longitude);
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) - math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    final deg = math.atan2(y, x) * (180.0 / math.pi);
    return (deg + 360.0) % 360.0;
  }

  static bool isSuspiciousFix(LocationFix previous, LocationFix next) {
    if (next.isMockProvider) return true;
    final seconds = next.recordedAt.difference(previous.recordedAt).inMilliseconds / 1000.0;
    if (seconds <= 0.1) return false;
    final distKm = OsrmRouteClient.haversineKm(previous.point, next.point);
    final speedKmh = (distKm / seconds) * 3600.0;
    return speedKmh > maxRealisticRoadSpeedKmh;
  }

  static double _rad(double deg) => deg * (math.pi / 180.0);
}
