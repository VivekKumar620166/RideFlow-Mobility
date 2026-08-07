import 'package:core_network/core_network.dart';
import '../../features/booking/data/datasources/booking_local_ds.dart';
import '../../features/booking/data/datasources/booking_remote_ds.dart';
import '../../features/booking/data/repositories/ride_repository_impl.dart';
import '../../features/booking/domain/usecases/quote_ride_route_usecase.dart';
import '../../features/booking/presentation/bloc/ride_bloc.dart';

class RiderDependencies {
  final RideBloc rideBloc;

  const RiderDependencies({required this.rideBloc});

  factory RiderDependencies.createDefault() {
    final repo = RideRepositoryImpl(
      local: InMemoryBookingLocalDataSource(),
      remote: OsrmBookingRemoteDataSource(routeClient: OsrmRouteClient()),
    );
    return RiderDependencies(
      rideBloc: RideBloc(
        repository: repo,
        quoteRoute: QuoteRideRouteUseCase(repo),
      )..add(const RideStarted()),
    );
  }
}
