import '../../features/dispatch/data/datasources/dispatch_local_ds.dart';
import '../../features/dispatch/data/datasources/dispatch_remote_ds.dart';
import '../../features/dispatch/data/repositories/dispatch_repository_impl.dart';
import '../../features/dispatch/domain/usecases/complete_trip_usecase.dart';
import '../../features/dispatch/presentation/bloc/driver_bloc.dart';
import '../../features/earnings/data/datasources/earnings_local_ds.dart';
import '../../features/earnings/data/repositories/earnings_repository_impl.dart';
import '../../features/earnings/domain/usecases/withdraw_earnings_usecase.dart';
import '../../features/earnings/presentation/bloc/earnings_bloc.dart';

class DriverDependencies {
  final DriverBloc driverBloc;
  final EarningsBloc earningsBloc;

  const DriverDependencies({
    required this.driverBloc,
    required this.earningsBloc,
  });

  factory DriverDependencies.createDefault() {
    final dispatchRepo = DispatchRepositoryImpl(
      local: InMemoryDispatchLocalDataSource(),
      remote: MockDispatchRemoteDataSource(),
    );
    final earningsRepo = EarningsRepositoryImpl(InMemoryEarningsLocalDataSource());
    return DriverDependencies(
      driverBloc: DriverBloc(
        repository: dispatchRepo,
        completeTrip: CompleteTripUseCase(dispatchRepo),
      ),
      earningsBloc: EarningsBloc(
        repository: earningsRepo,
        withdraw: WithdrawEarningsUseCase(earningsRepo),
      )..add(const EarningsLoaded()),
    );
  }
}
