import 'package:core_network/core_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:utils/utils.dart';
import '../../../../core/constants/rider_strings.dart';
import '../../../../shared/widgets/rider_app_card.dart';
import '../bloc/ride_bloc.dart';
import '../widgets/fare_breakdown_card.dart';
import '../widgets/route_map_card.dart';

class RiderHomePage extends StatefulWidget {
  const RiderHomePage({super.key});

  @override
  State<RiderHomePage> createState() => _RiderHomePageState();
}

class _RiderHomePageState extends State<RiderHomePage> {
  final _promoController = TextEditingController();
  int _selectedRating = 5;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(RiderStrings.appTitle)),
      body: BlocBuilder<RideBloc, RideState>(
        builder: (context, state) {
          final pickup = state.pickup;
          final dropoff = state.dropoff;
          final routeLabel = (pickup != null && dropoff != null)
              ? '${pickup.name} -> ${dropoff.name}'
              : RiderStrings.statusIdle;

          return ListView(
            padding: const EdgeInsets.all(AppDimens.spaceLg),
            children: [
              RouteMapCard(
                routeLabel: routeLabel,
                stageLabel: state.stage.name.toUpperCase(),
                quote: state.quote,
                driverFix: state.driverFix,
              ),
              const SizedBox(height: AppDimens.spaceMd),
              Wrap(
                spacing: AppDimens.spaceSm,
                children: RideVehicleTier.values.map((tier) {
                  final label = switch (tier) {
                    RideVehicleTier.auto => RiderStrings.tierAutoLabel,
                    RideVehicleTier.mini => RiderStrings.tierMiniLabel,
                    RideVehicleTier.sedan => RiderStrings.tierSedanLabel,
                  };
                  return ChoiceChip(
                    label: Text(label),
                    selected: tier == state.selectedTier,
                    onSelected: (_) => context.read<RideBloc>().add(RideTierSelected(tier)),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppDimens.spaceSm),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: MobilityInputField(
                      controller: _promoController,
                      hintText: RiderStrings.promoHint,
                    ),
                  ),
                  const SizedBox(width: AppDimens.spaceSm),
                  Expanded(
                    child: SecondaryActionButton(
                      label: RiderStrings.applyPromoAction,
                      onPressed: () => context
                          .read<RideBloc>()
                          .add(PromoCodeApplied(_promoController.text)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spaceMd),
              if (state.spoofWarning) ...[
                const RiderAppCard(
                  borderColor: AppColors.dangerRed,
                  child: Text(
                    RiderStrings.spoofWarningBanner,
                    style: TextStyle(color: AppColors.dangerRed),
                  ),
                ),
                const SizedBox(height: AppDimens.spaceMd),
              ],
              if (state.fareBreakdown != null) ...[
                FareBreakdownCard(breakdown: state.fareBreakdown!),
                const SizedBox(height: AppDimens.spaceMd),
              ],
              if (state.stage == RideStage.idle && pickup != null && dropoff != null)
                PrimaryActionButton(
                  label: RiderStrings.quoteAction,
                  onPressed: state.isLoading
                      ? null
                      : () => context
                          .read<RideBloc>()
                          .add(QuoteRequested(pickup.point, dropoff.point)),
                ),
              if (state.stage == RideStage.quoted) ...[
                PrimaryActionButton(
                  label: RiderStrings.bookAction,
                  onPressed: () => context.read<RideBloc>().add(const BookingConfirmed()),
                ),
                const SizedBox(height: AppDimens.spaceSm),
                SecondaryActionButton(
                  label: RiderStrings.cancelRideAction,
                  onPressed: () => context.read<RideBloc>().add(const RideCancelled()),
                ),
              ],
              if (state.stage == RideStage.assigned)
                PrimaryActionButton(
                  label: RiderStrings.statusInTrip,
                  onPressed: () => context.read<RideBloc>().add(const TripStarted()),
                ),
              if (state.stage == RideStage.inTrip) ...[
                Text(RiderStrings.rateDriverHeader, style: Theme.of(context).textTheme.titleSmall),
                Wrap(
                  spacing: AppDimens.spaceXs,
                  children: [3, 4, 5].map((stars) {
                    return ChoiceChip(
                      label: Text(RiderStrings.ratingChipLabel(stars)),
                      selected: _selectedRating == stars,
                      onSelected: (_) => setState(() => _selectedRating = stars),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppDimens.spaceSm),
                PrimaryActionButton(
                  label: RiderStrings.payAction,
                  color: AppColors.successGreen,
                  onPressed: () => context
                      .read<RideBloc>()
                      .add(PaymentCompleted(ratingStars: _selectedRating)),
                ),
              ],
              if (state.stage == RideStage.completed)
                PrimaryActionButton(
                  label: RiderStrings.resetAction,
                  onPressed: () => context.read<RideBloc>().add(const RideReset()),
                ),
              const SizedBox(height: AppDimens.spaceLg),
              Text(RiderStrings.recentTripsHeader, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppDimens.spaceSm),
              if (state.history.isEmpty)
                const Text(
                  RiderStrings.noTripsYet,
                  style: TextStyle(color: AppColors.textSecondary),
                )
              else
                ...state.history.map(
                  (trip) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
                    child: RiderAppCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(trip.routeLabel),
                          Text(
                            '${MobilityFormatters.formatInr(trip.fareInr)} · ${RiderStrings.ratingChipLabel(trip.ratingStars)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
