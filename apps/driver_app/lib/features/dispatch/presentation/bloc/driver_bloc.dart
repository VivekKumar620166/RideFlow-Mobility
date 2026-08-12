import 'package:core_location/core_location.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/driver_strings.dart';
import '../../domain/entities/dispatch_entity.dart';
import '../../domain/repositories/dispatch_repository.dart';
import '../../domain/usecases/complete_trip_usecase.dart';

enum DriverDutyStatus { offline, online, onTrip }

sealed class DriverEvent extends Equatable {
  const DriverEvent();

  @override
  List<Object?> get props => [];
}

class ToggleOnlineDuty extends DriverEvent {
  const ToggleOnlineDuty();
}

class SimulateDispatchPingRequested extends DriverEvent {
  const SimulateDispatchPingRequested();
}

class DispatchReceived extends DriverEvent {
  final IncomingDispatchEntity dispatch;

  const DispatchReceived(this.dispatch);

  @override
  List<Object?> get props => [dispatch];
}

class AcceptDispatch extends DriverEvent {
  const AcceptDispatch();
}

class CompleteTrip extends DriverEvent {
  const CompleteTrip();
}

class TelemetryTicked extends DriverEvent {
  final LocationFix fix;

  const TelemetryTicked(this.fix);

  @override
  List<Object?> get props => [fix];
}

class DriverState extends Equatable {
  final DriverDutyStatus status;
  final IncomingDispatchEntity? pendingDispatch;
  final IncomingDispatchEntity? activeTrip;
  final double todayEarningsInr;
  final int completedRides;
  final LocationFix? lastFix;
  final bool gpsSpoofFlagged;

  const DriverState({
    this.status = DriverDutyStatus.offline,
    this.pendingDispatch,
    this.activeTrip,
    this.todayEarningsInr = 0.0,
    this.completedRides = 0,
    this.lastFix,
    this.gpsSpoofFlagged = false,
  });

  DriverState copyWith({
    DriverDutyStatus? status,
    IncomingDispatchEntity? pendingDispatch,
    IncomingDispatchEntity? activeTrip,
    double? todayEarningsInr,
    int? completedRides,
    LocationFix? lastFix,
    bool? gpsSpoofFlagged,
    bool clearPending = false,
    bool clearActive = false,
  }) {
    return DriverState(
      status: status ?? this.status,
      pendingDispatch: clearPending ? null : (pendingDispatch ?? this.pendingDispatch),
      activeTrip: clearActive ? null : (activeTrip ?? this.activeTrip),
      todayEarningsInr: todayEarningsInr ?? this.todayEarningsInr,
      completedRides: completedRides ?? this.completedRides,
      lastFix: lastFix ?? this.lastFix,
      gpsSpoofFlagged: gpsSpoofFlagged ?? this.gpsSpoofFlagged,
    );
  }

  @override
  List<Object?> get props => [
        status,
        pendingDispatch,
        activeTrip,
        todayEarningsInr,
        completedRides,
        lastFix,
        gpsSpoofFlagged,
      ];
}

class DriverBloc extends Bloc<DriverEvent, DriverState> {
  final DispatchRepository _repository;
  final CompleteTripUseCase _completeTrip;

  DriverBloc({
    required DispatchRepository repository,
    required CompleteTripUseCase completeTrip,
  })  : _repository = repository,
        _completeTrip = completeTrip,
        super(const DriverState()) {
    on<ToggleOnlineDuty>(_onToggleOnline);
    on<SimulateDispatchPingRequested>(_onSimulatePing);
    on<DispatchReceived>((event, emit) {
      if (state.status == DriverDutyStatus.online) {
        emit(state.copyWith(pendingDispatch: event.dispatch));
      }
    });
    on<AcceptDispatch>(_onAccept);
    on<CompleteTrip>(_onComplete);
    on<TelemetryTicked>(_onTelemetry);
  }

  void _onToggleOnline(ToggleOnlineDuty _, Emitter<DriverState> emit) {
    if (state.status == DriverDutyStatus.offline) {
      emit(
        state.copyWith(
          status: DriverDutyStatus.online,
          lastFix: LocationFix(
            point: DriverStrings.initialDriverLocation,
            bearingDeg: 0,
            isMockProvider: false,
            recordedAt: DateTime.now(),
          ),
        ),
      );
    } else if (state.status == DriverDutyStatus.online) {
      emit(state.copyWith(status: DriverDutyStatus.offline, clearPending: true));
    }
  }

  Future<void> _onSimulatePing(
    SimulateDispatchPingRequested _,
    Emitter<DriverState> emit,
  ) async {
    if (state.status != DriverDutyStatus.online) return;
    final offer = await _repository.fetchSampleOffer();
    emit(state.copyWith(pendingDispatch: offer));
  }

  void _onAccept(AcceptDispatch _, Emitter<DriverState> emit) {
    final pending = state.pendingDispatch;
    if (pending == null) return;
    emit(state.copyWith(status: DriverDutyStatus.onTrip, activeTrip: pending, clearPending: true));
  }

  Future<void> _onComplete(CompleteTrip _, Emitter<DriverState> emit) async {
    final trip = state.activeTrip;
    if (trip == null) return;
    final summary = await _completeTrip(trip);
    emit(
      state.copyWith(
        status: DriverDutyStatus.online,
        todayEarningsInr: summary.todayEarningsInr,
        completedRides: summary.completedRides,
        clearActive: true,
      ),
    );
  }

  void _onTelemetry(TelemetryTicked event, Emitter<DriverState> emit) {
    final prev = state.lastFix;
    if (prev != null && LocationGuard.isSuspiciousFix(prev, event.fix)) {
      emit(state.copyWith(gpsSpoofFlagged: true));
      return;
    }
    emit(state.copyWith(lastFix: event.fix, gpsSpoofFlagged: false));
  }
}
