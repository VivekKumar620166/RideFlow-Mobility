import 'package:flutter/material.dart';
import 'package:utils/utils.dart';

class DriverStatusBadge extends StatelessWidget {
  final String label;
  final bool isOffline;

  const DriverStatusBadge({
    super.key,
    required this.label,
    required this.isOffline,
  });

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: label,
      backgroundColor: isOffline ? AppColors.dangerRedBg : AppColors.successGreenBg,
      textColor: isOffline ? AppColors.dangerRed : AppColors.successGreen,
    );
  }
}
