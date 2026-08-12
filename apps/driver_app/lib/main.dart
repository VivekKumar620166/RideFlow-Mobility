import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:utils/utils.dart';
import 'core/constants/driver_strings.dart';
import 'core/di/driver_di.dart';
import 'features/dispatch/domain/entities/dispatch_entity.dart';
import 'features/dispatch/presentation/bloc/driver_bloc.dart';
import 'features/dispatch/presentation/pages/driver_home_page.dart';
import 'features/earnings/presentation/bloc/earnings_bloc.dart';
import 'features/earnings/presentation/pages/earnings_page.dart';

void main() {
  runApp(DriverApp(deps: DriverDependencies.createDefault()));
}

class DriverApp extends StatelessWidget {
  final DriverDependencies deps;

  const DriverApp({super.key, required this.deps});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: deps.driverBloc),
        BlocProvider.value(value: deps.earningsBloc),
      ],
      child: MaterialApp(
        title: DriverStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const DriverShellPage(),
      ),
    );
  }
}

class DriverShellPage extends StatefulWidget {
  const DriverShellPage({super.key});

  @override
  State<DriverShellPage> createState() => _DriverShellPageState();
}

class _DriverShellPageState extends State<DriverShellPage> {
  int _tab = 0;
  IncomingDispatchEntity? _prevActiveTrip;

  @override
  Widget build(BuildContext context) {
    return BlocListener<DriverBloc, DriverState>(
      listener: (context, state) {
        if (_prevActiveTrip != null && state.activeTrip == null && state.completedRides > 0) {
          final doneTrip = _prevActiveTrip!;
          context.read<EarningsBloc>().add(
                TripPayoutRecorded(
                  rideId: doneTrip.rideId,
                  routeLabel: '${doneTrip.pickupLabel} -> ${doneTrip.dropoffLabel}',
                  grossInr: doneTrip.payoutInr,
                ),
              );
        }
        _prevActiveTrip = state.activeTrip;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(DriverStrings.appTitle)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (idx) => setState(() => _tab = idx),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.local_taxi_outlined), label: DriverStrings.tabDispatch),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: DriverStrings.tabEarnings),
          ],
        ),
        body: IndexedStack(
          index: _tab,
          children: const [
            DriverHomePage(),
            EarningsPage(),
          ],
        ),
      ),
    );
  }
}
