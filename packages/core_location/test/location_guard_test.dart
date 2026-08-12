import 'package:core_location/core_location.dart';
import 'package:core_network/core_network.dart';
import 'package:test/test.dart';

void main() {
  test('calculates compass bearing accurately and flags impossible GPS jumps', () {
    final bearingNorth = LocationGuard.calculateBearingDeg(
      const GeoPoint(12.90, 77.59),
      const GeoPoint(13.00, 77.59),
    );
    expect(bearingNorth, closeTo(0.0, 1.0));

    final t0 = DateTime(2026, 1, 1, 10, 0, 0);
    final t1 = DateTime(2026, 1, 1, 10, 0, 2);
    final prev = LocationFix(point: const GeoPoint(12.90, 77.59), bearingDeg: 0, isMockProvider: false, recordedAt: t0);
    final jump = LocationFix(point: const GeoPoint(14.50, 77.59), bearingDeg: 0, isMockProvider: false, recordedAt: t1);

    expect(LocationGuard.isSuspiciousFix(prev, jump), isTrue);
  });
}
