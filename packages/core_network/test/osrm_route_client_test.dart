import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  test('enforces minimum fare and falls back cleanly on network failure', () async {
    final dio = _MockDio();
    when(() => dio.get<Map<String, dynamic>>(any(), queryParameters: any(named: 'queryParameters')))
        .thenThrow(DioException(requestOptions: RequestOptions(path: '/route')));

    final client = OsrmRouteClient(dio: dio);
    final quote = await client.fetchRouteQuote(
      pickup: const GeoPoint(12.9716, 77.5946),
      dropoff: const GeoPoint(12.9720, 77.5950),
    );

    expect(quote.isLiveOsrm, isFalse);
    expect(quote.estimatedFareInr, greaterThanOrEqualTo(MobilityEnvConfig.minFareInr));
    expect(quote.polyline.length, greaterThanOrEqualTo(2));
  });

  test('computes tiered fare breakdown with promo discount and minimum fare floor', () {
    final sedanWithPromo = FareCalculator.calculate(
      distanceKm: 8.0,
      durationMinutes: 20.0,
      tier: RideVehicleTier.sedan,
      promoCode: 'SAVE20',
    );
    expect(sedanWithPromo.discountInr, greaterThan(0));
    expect(sedanWithPromo.netTotalInr, greaterThan(MobilityEnvConfig.minFareInr));

    final floorAuto = FareCalculator.calculate(
      distanceKm: 0.2,
      durationMinutes: 1.0,
      tier: RideVehicleTier.auto,
      promoCode: 'SAVE20',
    );
    expect(floorAuto.netTotalInr, MobilityEnvConfig.minFareInr);
  });
}
