import 'package:core_network/core_network.dart';
import 'package:flutter/material.dart';
import 'package:utils/utils.dart';
import '../../../../core/constants/rider_strings.dart';
import '../../../../shared/widgets/rider_app_card.dart';

class FareBreakdownCard extends StatelessWidget {
  final FareBreakdown breakdown;

  const FareBreakdownCard({super.key, required this.breakdown});

  @override
  Widget build(BuildContext context) {
    return RiderAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            RiderStrings.fareBreakdownHeader,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppDimens.spaceSm),
          MobilityMetricRow(
            label: RiderStrings.baseFareLabel,
            value: MobilityFormatters.formatInr(breakdown.baseFareInr),
          ),
          MobilityMetricRow(
            label: RiderStrings.distanceFareLabel,
            value: MobilityFormatters.formatInr(breakdown.distanceFareInr),
          ),
          MobilityMetricRow(
            label: RiderStrings.timeFareLabel,
            value: MobilityFormatters.formatInr(breakdown.timeFareInr),
          ),
          if (breakdown.tierAdjustmentInr != 0)
            MobilityMetricRow(
              label: RiderStrings.tierAdjustmentLabel,
              value: MobilityFormatters.formatInr(breakdown.tierAdjustmentInr),
            ),
          if (breakdown.discountInr > 0)
            MobilityMetricRow(
              label: RiderStrings.promoDiscountLabel,
              value: '-${MobilityFormatters.formatInr(breakdown.discountInr)}',
              valueColor: AppColors.successGreen,
            ),
          const Divider(color: AppColors.borderSubtle),
          MobilityMetricRow(
            label: RiderStrings.totalFareLabel,
            value: MobilityFormatters.formatInr(breakdown.netTotalInr),
          ),
        ],
      ),
    );
  }
}
