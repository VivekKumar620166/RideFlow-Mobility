import 'package:core_location/core_location.dart';
import 'package:core_network/core_network.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/rider_strings.dart';
import '../../domain/entities/ride_landmark_entity.dart';
import '../../domain/repositories/ride_repository.dart';
import '../../domain/usecases/quote_ride_route_usecase.dart';

enum RideStage { idle, quoted, assigned, inTrip, completed }

sealed class RideEvent extends Equatable {
  const RideEvent();

  @override
  List<Object?> get props => [];
}

class RideStarted extends RideEvent {
  const RideStarted();
}

class RideTierSelected extends RideEvent {
  final RideVehicleTier tier;

  const RideTierSelected(this.tier);

  @override
  List<Object?> get props => [tier];
}

class PromoCodeApplied extends RideEvent {
  final String code;

  const PromoCodeApplied(this.code);

  @override
  List<Object?> get props => [code];
}

class QuoteRequested extends RideEvent {
  final GeoPoint pickup;
  final GeoPoint dropoff;

  const QuoteRequested(this.pickup, this.dropoff);

  @override
  List<Object?> get props => [pickup, dropoff];
}

class BookingConfirmed extends RideEvent {
  const BookingConfirmed();
}

class RideCancelled extends RideEvent {
  const RideCancelled();
}

class DriverPositionUpdated extends RideEvent {
  final LocationFix fix;

  const DriverPositionUpdated(this.fix);

  @override
  List<Object?> get props => [fix];
}

class TripStarted extends RideEvent {
  const TripStarted();
}

class PaymentCompleted extends RideEvent {
  final int ratingStars;

  const PaymentCompleted({this.ratingStars = 5});

  @override
  List<Object?> get props => [ratingStars];
}

class RideReset extends RideEvent {
  const RideReset();
}

class RideState extends Equatable {
  final RideStage stage;
  final RideVehicleTier selectedTier;
  final String promoCode;
  final RideLandmarkEntity? pickup;
  final RideLandmarkEntity? dropoff;
  final RouteQuote? quote;
  final FareBreakdown? fareBreakdown;
  final LocationFix? driverFix;
  final List<CompletedRideEntity> history;
  final bool spoofWarning;
  final bool isLoading;
  final String? errorMessage;

  const RideState({
    this.stage = RideStage.idle,
    this.selectedTier = RideVehicleTier.mini,
    this.promoCode = '',
    this.pickup,
    this.dropoff,
    this.quote,
    this.fareBreakdown,
    this.driverFix,
    this.history = const [],
    this.spoofWarning = false,
    this.isLoading = false,
    this.errorMessage,
  });

  RideState copyWith({
    RideStage? stage,
    RideVehicleTier? selectedTier,
    String? promoCode,
    RideLandmarkEntity? pickup,
    RideLandmarkEntity? dropoff,
    RouteQuote? quote,
    FareBreakdown? fareBreakdown,
    LocationFix? driverFix,
    List<CompletedRideEntity>? history,
    bool? spoofWarning,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RideState(
      stage: stage ?? this.stage,
      selectedTier: selectedTier ?? this.selectedTier,
      promoCode: promoCode ?? this.promoCode,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      quote: quote ?? this.quote,
      fareBreakdown: fareBreakdown ?? this.fareBreakdown,
      driverFix: driverFix ?? this.driverFix,
      history: history ?? this.history,
      spoofWarning: spoofWarning ?? this.spoofWarning,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        stage,
        selectedTier,
        promoCode,
        pickup,
        dropoff,
        quote,
        fareBreakdown,
        driverFix,
        history,
        spoofWarning,
        isLoading,
        errorMessage,
      ];
}

class RideBloc extends Bloc<RideEvent, RideState> {
  final RideRepository _repository;
  final QuoteRideRouteUseCase _quoteRoute;

  RideBloc({
    required RideRepository repository,
    required QuoteRideRouteUseCase quoteRoute,
  })  : _repository = repository,
        _quoteRoute = quoteRoute,
        super(const RideState()) {
    on<RideStarted>(_onStarted);
    on<RideTierSelected>(_onTierSelected);
    on<PromoCodeApplied>(_onPromoApplied);
    on<QuoteRequested>(_onQuoteRequested);
    on<BookingConfirmed>(_onBookingConfirmed);
    on<RideCancelled>(_onCancelled);
    on<DriverPositionUpdated>(_onDriverPositionUpdated);
    on<TripStarted>((_, emit) => emit(state.copyWith(stage: RideStage.inTrip)));
    on<PaymentCompleted>(_onPaymentCompleted);
    on<RideReset>((_, emit) => emit(
          RideState(
            pickup: state.pickup,
            dropoff: state.dropoff,
            history: state.history,
            selectedTier: state.selectedTier,
          ),
        ));
  }

  Future<void> _onStarted(RideStarted _, Emitter<RideState> emit) async {
    final (pickup, dropoff) = await _repository.loadDefaultRoute();
    final history = await _repository.loadHistory();
    emit(state.copyWith(pickup: pickup, dropoff: dropoff, history: history));
  }

  void _onTierSelected(RideTierSelected event, Emitter<RideState> emit) {
    final q = state.quote;
    emit(
      state.copyWith(
        selectedTier: event.tier,
        fareBreakdown: q == null
            ? state.fareBreakdown
            : FareCalculator.calculate(
                distanceKm: q.distanceKm,
                durationMinutes: q.durationMinutes,
                tier: event.tier,
                promoCode: state.promoCode,
              ),
      ),
    );
  }

  void _onPromoApplied(PromoCodeApplied event, Emitter<RideState> emit) {
    final q = state.quote;
    final cleanCode = event.code.trim().toUpperCase();
    emit(
      state.copyWith(
        promoCode: cleanCode,
        fareBreakdown: q == null
            ? state.fareBreakdown
            : FareCalculator.calculate(
                distanceKm: q.distanceKm,
                durationMinutes: q.durationMinutes,
                tier: state.selectedTier,
                promoCode: cleanCode,
              ),
      ),
    );
  }

  Future<void> _onQuoteRequested(QuoteRequested event, Emitter<RideState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      final quote = await _quoteRoute(event.pickup, event.dropoff);
      final breakdown = FareCalculator.calculate(
        distanceKm: quote.distanceKm,
        durationMinutes: quote.durationMinutes,
        tier: state.selectedTier,
        promoCode: state.promoCode,
      );
      emit(
        state.copyWith(
          stage: RideStage.quoted,
          quote: quote,
          fareBreakdown: breakdown,
          isLoading: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onBookingConfirmed(BookingConfirmed _, Emitter<RideState> emit) {
    final polyline = state.quote?.polyline;
    final start = (polyline != null && polyline.isNotEmpty)
        ? polyline.first
        : RiderRoutePresets.defaultDriverStart;
    emit(
      state.copyWith(
        stage: RideStage.assigned,
        driverFix: LocationFix(
          point: start,
          bearingDeg: 0,
          isMockProvider: false,
          recordedAt: DateTime.now(),
        ),
        spoofWarning: false,
      ),
    );
  }

  void _onCancelled(RideCancelled _, Emitter<RideState> emit) {
    emit(
      RideState(
        stage: RideStage.idle,
        pickup: state.pickup,
        dropoff: state.dropoff,
        history: state.history,
        selectedTier: state.selectedTier,
      ),
    );
  }

  void _onDriverPositionUpdated(DriverPositionUpdated event, Emitter<RideState> emit) {
    final prev = state.driverFix;
    final suspicious = prev != null && LocationGuard.isSuspiciousFix(prev, event.fix);
    if (suspicious) {
      emit(state.copyWith(spoofWarning: true));
      return;
    }
    emit(state.copyWith(driverFix: event.fix, spoofWarning: false));
  }

  Future<void> _onPaymentCompleted(PaymentCompleted event, Emitter<RideState> emit) async {
    final quote = state.quote;
    final totalInr = state.fareBreakdown?.netTotalInr ?? quote?.estimatedFareInr;
    if (quote != null && totalInr != null && state.pickup != null && state.dropoff != null) {
      await _repository.saveCompletedRide(
        CompletedRideEntity(
          routeLabel: '${state.pickup!.name} -> ${state.dropoff!.name}',
          fareInr: totalInr,
          durationMinutes: quote.durationMinutes.round(),
          ratingStars: event.ratingStars,
        ),
      );
    }
    final updatedHistory = await _repository.loadHistory();
    emit(state.copyWith(stage: RideStage.completed, history: updatedHistory));
  }
}
