import 'package:bloc_test/bloc_test.dart';
import 'package:driver_app/features/dispatch/data/datasources/dispatch_local_ds.dart';
import 'package:driver_app/features/dispatch/data/datasources/dispatch_remote_ds.dart';
import 'package:driver_app/features/dispatch/data/repositories/dispatch_repository_impl.dart';
import 'package:driver_app/features/dispatch/domain/entities/dispatch_entity.dart';
import 'package:driver_app/features/dispatch/domain/usecases/complete_trip_usecase.dart';
import 'package:driver_app/features/dispatch/presentation/bloc/driver_bloc.dart';
import 'package:driver_app/features/earnings/data/datasources/earnings_local_ds.dart';
import 'package:driver_app/features/earnings/data/repositories/earnings_repository_impl.dart';
import 'package:driver_app/features/earnings/domain/usecases/withdraw_earnings_usecase.dart';
import 'package:driver_app/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dispatch = IncomingDispatchEntity(
    rideId: 'RD-101',
    pickupLabel: 'Indiranagar',
    dropoffLabel: 'MG Road',
    payoutInr: 180,
  );

  blocTest<DriverBloc, DriverState>(
    'tracks online duty, trip acceptance, completion, and earnings accumulation',
    build: () {
      final repo = DispatchRepositoryImpl(
        local: InMemoryDispatchLocalDataSource(),
        remote: MockDispatchRemoteDataSource(),
      );
      return DriverBloc(repository: repo, completeTrip: CompleteTripUseCase(repo));
    },
    act: (bloc) {
      bloc.add(const ToggleOnlineDuty());
      bloc.add(const DispatchReceived(dispatch));
      bloc.add(const AcceptDispatch());
      bloc.add(const CompleteTrip());
    },
    wait: const Duration(milliseconds: 20),
    verify: (bloc) {
      expect(bloc.state.status, DriverDutyStatus.online);
      expect(bloc.state.completedRides, 1);
      expect(bloc.state.todayEarningsInr, 180);
      expect(bloc.state.activeTrip, isNull);
    },
  );

  blocTest<EarningsBloc, EarningsState>(
    'computes 15% commission deduction and processes instant UPI payout withdrawal',
    build: () {
      final repo = EarningsRepositoryImpl(InMemoryEarningsLocalDataSource());
      return EarningsBloc(repository: repo, withdraw: WithdrawEarningsUseCase(repo));
    },
    act: (bloc) async {
      bloc.add(const TripPayoutRecorded(rideId: 'RD-101', routeLabel: 'A -> B', grossInr: 200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const InstantPayoutRequested());
    },
    wait: const Duration(milliseconds: 20),
    verify: (bloc) {
      expect(bloc.state.grossTotalInr, 200);
      expect(bloc.state.commissionTotalInr, 30);
      expect(bloc.state.netTotalInr, 170);
      expect(bloc.state.withdrawableInr, 0);
    },
  );
}
