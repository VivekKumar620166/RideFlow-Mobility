import 'package:bloc_test/bloc_test.dart';
import 'package:core_location/core_location.dart';
import 'package:core_network/core_network.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rider_app/features/booking/domain/entities/ride_landmark_entity.dart';
import 'package:rider_app/features/booking/domain/repositories/ride_repository.dart';
import 'package:rider_app/features/booking/domain/usecases/quote_ride_route_usecase.dart';
import 'package:rider_app/features/booking/presentation/bloc/ride_bloc.dart';

class _MockRideRepo extends Mock implements RideRepository {}

void main() {
  late _MockRideRepo repo;

  setUpAll(() {
    registerFallbackValue(const GeoPoint(0, 0));
  });

  setUp(() {
    repo = _MockRideRepo();
    when(() => repo.loadHistory()).thenAnswer((_) async => const []);
  });

  blocTest<RideBloc, RideState>(
    'transitions idle -> quoted, updates tier/promo breakdown, and handles cancellation',
    build: () {
      when(() => repo.quoteRoute(any(), any())).thenAnswer(
        (_) async => const RouteQuote(
          polyline: [GeoPoint(12.97, 77.59), GeoPoint(12.93, 77.62)],
          distanceKm: 6.2,
          durationMinutes: 18,
          estimatedFareInr: 162.8,
          isLiveOsrm: true,
        ),
      );
      return RideBloc(repository: repo, quoteRoute: QuoteRideRouteUseCase(repo));
    },
    act: (bloc) {
      bloc.add(const QuoteRequested(GeoPoint(12.97, 77.59), GeoPoint(12.93, 77.62)));
      bloc.add(const RideTierSelected(RideVehicleTier.sedan));
      bloc.add(const PromoCodeApplied('SAVE20'));
      bloc.add(const RideCancelled());
    },
    verify: (bloc) {
      expect(bloc.state.stage, RideStage.idle);
      expect(bloc.state.selectedTier, RideVehicleTier.sedan);
      expect(bloc.state.fareBreakdown, isNull);
    },
  );

  blocTest<RideBloc, RideState>(
    'flags spoofed mock location provider fixes and loads preset landmarks',
    build: () {
      when(() => repo.loadDefaultRoute()).thenAnswer(
        (_) async => const (
          RideLandmarkEntity(name: 'Indiranagar', point: GeoPoint(12.9784, 77.6408)),
          RideLandmarkEntity(name: 'Koramangala', point: GeoPoint(12.9352, 77.6245)),
        ),
      );
      return RideBloc(repository: repo, quoteRoute: QuoteRideRouteUseCase(repo));
    },
    act: (bloc) {
      bloc.add(const RideStarted());
      bloc.add(const BookingConfirmed());
      bloc.add(
        DriverPositionUpdated(
          LocationFix(
            point: const GeoPoint(12.9718, 77.5950),
            bearingDeg: 45,
            isMockProvider: true,
            recordedAt: DateTime(2026, 1, 1, 10, 0, 5),
          ),
        ),
      );
    },
    verify: (bloc) {
      expect(bloc.state.pickup?.name, 'Indiranagar');
      expect(bloc.state.spoofWarning, isTrue);
    },
  );
}
