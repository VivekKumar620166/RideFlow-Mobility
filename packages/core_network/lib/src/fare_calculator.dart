import 'dart:math' as math;
import 'package:equatable/equatable.dart';
import 'env_config.dart';

enum RideVehicleTier {
  auto(multiplier: 0.78, etaOffsetMin: -2),
  mini(multiplier: 1.0, etaOffsetMin: 0),
  sedan(multiplier: 1.32, etaOffsetMin: 2);

  final double multiplier;
  final int etaOffsetMin;

  const RideVehicleTier({required this.multiplier, required this.etaOffsetMin});
}

class FareBreakdown extends Equatable {
  final double baseFareInr;
  final double distanceFareInr;
  final double timeFareInr;
  final double tierAdjustmentInr;
  final double discountInr;
  final double netTotalInr;

  const FareBreakdown({
    required this.baseFareInr,
    required this.distanceFareInr,
    required this.timeFareInr,
    required this.tierAdjustmentInr,
    required this.discountInr,
    required this.netTotalInr,
  });

  @override
  List<Object?> get props => [
        baseFareInr,
        distanceFareInr,
        timeFareInr,
        tierAdjustmentInr,
        discountInr,
        netTotalInr,
      ];
}

class FareCalculator {
  static const Map<String, double> _promoRates = {
    'SAVE20': 0.20,
    'CORP15': 0.15,
  };

  static FareBreakdown calculate({
    required double distanceKm,
    required double durationMinutes,
    required RideVehicleTier tier,
    String promoCode = '',
  }) {
    final base = MobilityEnvConfig.baseFareInr;
    final distFee = distanceKm * MobilityEnvConfig.perKmRateInr;
    final timeFee = durationMinutes * MobilityEnvConfig.perMinuteRateInr;
    final standardTotal = base + distFee + timeFee;
    final tieredGross = standardTotal * tier.multiplier;
    final tierDiff = tieredGross - standardTotal;

    final rate = _promoRates[promoCode.trim().toUpperCase()] ?? 0.0;
    final discount = tieredGross * rate;
    final finalFare = math.max(
      MobilityEnvConfig.minFareInr,
      ((tieredGross - discount) * 100).roundToDouble() / 100,
    );

    return FareBreakdown(
      baseFareInr: (base * 100).roundToDouble() / 100,
      distanceFareInr: (distFee * 100).roundToDouble() / 100,
      timeFareInr: (timeFee * 100).roundToDouble() / 100,
      tierAdjustmentInr: (tierDiff * 100).roundToDouble() / 100,
      discountInr: (discount * 100).roundToDouble() / 100,
      netTotalInr: finalFare,
    );
  }
}
