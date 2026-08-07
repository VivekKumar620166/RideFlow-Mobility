import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:utils/utils.dart';
import 'core/constants/rider_strings.dart';
import 'core/di/rider_di.dart';
import 'features/booking/presentation/pages/rider_home_page.dart';

void main() {
  runApp(RiderApp(deps: RiderDependencies.createDefault()));
}

class RiderApp extends StatelessWidget {
  final RiderDependencies deps;

  const RiderApp({super.key, required this.deps});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: RiderStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: BlocProvider.value(
        value: deps.rideBloc,
        child: const RiderHomePage(),
      ),
    );
  }
}
