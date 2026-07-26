import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:utils/utils.dart';
import '../../../../core/constants/driver_strings.dart';
import '../../../../shared/widgets/driver_status_badge.dart';
import '../bloc/driver_bloc.dart';

class DriverHomePage extends StatelessWidget {
  const DriverHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(DriverStrings.appTitle)),
      body: BlocBuilder<DriverBloc, DriverState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppDimens.spaceLg),
            children: [
              MobilityCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          DriverStrings.todayEarnings,
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                        Text(
                          MobilityFormatters.formatInr(state.todayEarningsInr),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${DriverStrings.completedCountPrefix}${state.completedRides}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                    DriverStatusBadge(
                      label: state.status.name.toUpperCase(),
                      isOffline: state.status == DriverDutyStatus.offline,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.spaceMd),
              if (state.status != DriverDutyStatus.onTrip)
                PrimaryActionButton(
                  label: state.status == DriverDutyStatus.offline
                      ? DriverStrings.goOnline
                      : DriverStrings.goOffline,
                  onPressed: () => context.read<DriverBloc>().add(const ToggleOnlineDuty()),
                ),
              if (state.status == DriverDutyStatus.online && state.pendingDispatch == null) ...[
                const SizedBox(height: AppDimens.spaceSm),
                SecondaryActionButton(
                  label: DriverStrings.simulatePing,
                  onPressed: () =>
                      context.read<DriverBloc>().add(const SimulateDispatchPingRequested()),
                ),
              ],
              if (state.pendingDispatch != null) ...[
                const SizedBox(height: AppDimens.spaceMd),
                MobilityCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${state.pendingDispatch!.pickupLabel} -> ${state.pendingDispatch!.dropoffLabel}'),
                      Text(MobilityFormatters.formatInr(state.pendingDispatch!.payoutInr)),
                      const SizedBox(height: AppDimens.spaceSm),
                      PrimaryActionButton(
                        label: DriverStrings.acceptRide,
                        color: AppColors.successGreen,
                        onPressed: () => context.read<DriverBloc>().add(const AcceptDispatch()),
                      ),
                    ],
                  ),
                ),
              ],
              if (state.activeTrip != null) ...[
                const SizedBox(height: AppDimens.spaceMd),
                PrimaryActionButton(
                  label:
                      '${DriverStrings.completeRide} (${MobilityFormatters.formatInr(state.activeTrip!.payoutInr)})',
                  color: AppColors.successGreen,
                  onPressed: () => context.read<DriverBloc>().add(const CompleteTrip()),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
