import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/payout_entry_entity.dart';
import '../../domain/repositories/earnings_repository.dart';
import '../../domain/usecases/withdraw_earnings_usecase.dart';

sealed class EarningsEvent extends Equatable {
  const EarningsEvent();

  @override
  List<Object?> get props => [];
}

class EarningsLoaded extends EarningsEvent {
  const EarningsLoaded();
}

class TripPayoutRecorded extends EarningsEvent {
  final String rideId;
  final String routeLabel;
  final double grossInr;

  const TripPayoutRecorded({
    required this.rideId,
    required this.routeLabel,
    required this.grossInr,
  });

  @override
  List<Object?> get props => [rideId, routeLabel, grossInr];
}

class InstantPayoutRequested extends EarningsEvent {
  const InstantPayoutRequested();
}

class EarningsState extends Equatable {
  final List<PayoutEntryEntity> entries;
  final double withdrawnInr;

  const EarningsState({
    this.entries = const [],
    this.withdrawnInr = 0.0,
  });

  double get grossTotalInr => entries.fold(0.0, (acc, e) => acc + e.grossInr);
  double get commissionTotalInr => entries.fold(0.0, (acc, e) => acc + e.commissionInr);
  double get netTotalInr => entries.fold(0.0, (acc, e) => acc + e.netInr);
  double get withdrawableInr => (netTotalInr - withdrawnInr).clamp(0.0, double.infinity);

  @override
  List<Object?> get props => [entries, withdrawnInr];
}

class EarningsBloc extends Bloc<EarningsEvent, EarningsState> {
  final EarningsRepository _repository;
  final WithdrawEarningsUseCase _withdraw;

  EarningsBloc({
    required EarningsRepository repository,
    required WithdrawEarningsUseCase withdraw,
  })  : _repository = repository,
        _withdraw = withdraw,
        super(const EarningsState()) {
    on<EarningsLoaded>((_, emit) async {
      emit(
        EarningsState(
          entries: await _repository.loadLedger(),
          withdrawnInr: await _repository.loadWithdrawnTotal(),
        ),
      );
    });
    on<TripPayoutRecorded>((e, emit) async {
      final entries = await _repository.recordTripPayout(
        rideId: e.rideId,
        routeLabel: e.routeLabel,
        grossInr: e.grossInr,
      );
      emit(EarningsState(entries: entries, withdrawnInr: state.withdrawnInr));
    });
    on<InstantPayoutRequested>((_, emit) async {
      final available = state.withdrawnInr;
      final newTotalWithdrawn = available + await _withdraw(state.withdrawableInr);
      emit(EarningsState(entries: state.entries, withdrawnInr: newTotalWithdrawn));
    });
  }
}
