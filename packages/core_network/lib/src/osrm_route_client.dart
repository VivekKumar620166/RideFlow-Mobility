import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'env_config.dart';

class GeoPoint extends Equatable {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  @override
  List<Object?> get props => [latitude, longitude];
}

class RouteQuote extends Equatable {
  final List<GeoPoint> polyline;
  final double distanceKm;
  final double durationMinutes;
  final double estimatedFareInr;
  final bool isLiveOsrm;

  const RouteQuote({
    required this.polyline,
    required this.distanceKm,
    required this.durationMinutes,
    required this.estimatedFareInr,
    required this.isLiveOsrm,
  });

  @override
  List<Object?> get props => [polyline, distanceKm, durationMinutes, estimatedFareInr, isLiveOsrm];
}

class OsrmRouteClient {
  final Dio _dio;

  OsrmRouteClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: MobilityEnvConfig.osrmBaseUrl,
                connectTimeout: const Duration(seconds: 6),
                receiveTimeout: const Duration(seconds: 6),
              ),
            );

  Future<RouteQuote> fetchRouteQuote({
    required GeoPoint pickup,
    required GeoPoint dropoff,
  }) async {
    try {
      final path =
          '/route/v1/driving/${pickup.longitude},${pickup.latitude};${dropoff.longitude},${dropoff.latitude}';
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {'overview': 'full', 'geometries': 'geojson'},
      );
      final routes = response.data?['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) {
        return _buildHaversineFallback(pickup, dropoff);
      }

      final route = routes.first as Map<String, dynamic>;
      final distKm = ((route['distance'] as num).toDouble()) / 1000.0;
      final durMin = ((route['duration'] as num).toDouble()) / 60.0;
      final coords = (route['geometry']?['coordinates'] as List<dynamic>? ?? const [])
          .map((e) {
            final pair = e as List<dynamic>;
            return GeoPoint((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
          })
          .toList();

      return RouteQuote(
        polyline: coords.isEmpty ? [pickup, dropoff] : coords,
        distanceKm: distKm,
        durationMinutes: durMin,
        estimatedFareInr: computeFareInr(distKm, durMin),
        isLiveOsrm: true,
      );
    } on DioException {
      return _buildHaversineFallback(pickup, dropoff);
    }
  }

  static double computeFareInr(double distanceKm, double durationMinutes) {
    final raw = MobilityEnvConfig.baseFareInr +
        (distanceKm * MobilityEnvConfig.perKmRateInr) +
        (durationMinutes * MobilityEnvConfig.perMinuteRateInr);
    return math.max(MobilityEnvConfig.minFareInr, (raw * 100).roundToDouble() / 100);
  }

  static RouteQuote _buildHaversineFallback(GeoPoint a, GeoPoint b) {
    final distKm = haversineKm(a, b);
    final roadKm = distKm * 1.25;
    final durMin = math.max(3.0, (roadKm / 28.0) * 60.0);
    return RouteQuote(
      polyline: [a, GeoPoint((a.latitude + b.latitude) / 2, (a.longitude + b.longitude) / 2), b],
      distanceKm: roadKm,
      durationMinutes: durMin,
      estimatedFareInr: computeFareInr(roadKm, durMin),
      isLiveOsrm: false,
    );
  }

  static double haversineKm(GeoPoint a, GeoPoint b) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(b.latitude - a.latitude);
    final dLon = _toRad(b.longitude - a.longitude);
    final sinLat = math.sin(dLat / 2);
    final sinLon = math.sin(dLon / 2);
    final h = sinLat * sinLat +
        math.cos(_toRad(a.latitude)) * math.cos(_toRad(b.latitude)) * sinLon * sinLon;
    return 2 * earthRadiusKm * math.asin(math.sqrt(h));
  }

  static double _toRad(double deg) => deg * (math.pi / 180.0);
}
