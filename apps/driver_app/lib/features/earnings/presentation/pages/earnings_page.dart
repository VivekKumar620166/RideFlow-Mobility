import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:utils/utils.dart';
import '../../../../core/constants/driver_strings.dart';
import '../bloc/earnings_bloc.dart';

class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EarningsBloc, EarningsState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(AppDimens.spaceLg),
          children: [
            MobilityCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MobilityMetricRow(
                    label: DriverStrings.grossEarningsLabel,
                    value: MobilityFormatters.formatInr(state.grossTotalInr),
                  ),
                  MobilityMetricRow(
                    label: DriverStrings.commissionLabel,
                    value: '-${MobilityFormatters.formatInr(state.commissionTotalInr)}',
                    valueColor: AppColors.dangerRed,
                  ),
                  const Divider(color: AppColors.borderSubtle),
                  MobilityMetricRow(
                    label: DriverStrings.withdrawableLabel,
                    value: MobilityFormatters.formatInr(state.withdrawableInr),
                    valueColor: AppColors.successGreen,
                  ),
                  const SizedBox(height: AppDimens.spaceSm),
                  PrimaryActionButton(
                    label: DriverStrings.withdrawCta,
                    onPressed: state.withdrawableInr > 0
                        ? () => context.read<EarningsBloc>().add(const InstantPayoutRequested())
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spaceMd),
            if (state.entries.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppDimens.spaceLg),
                  child: Text(
                    DriverStrings.payoutEmpty,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else
              ...state.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
                  child: MobilityCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text('${entry.rideId} · ${entry.routeLabel}')),
                        Text(
                          MobilityFormatters.formatInr(entry.netInr),
                          style: const TextStyle(
                            color: AppColors.successGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
