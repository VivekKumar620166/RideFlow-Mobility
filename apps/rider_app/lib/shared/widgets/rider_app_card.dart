import 'package:flutter/material.dart';
import 'package:utils/utils.dart';

class RiderAppCard extends StatelessWidget {
  final Widget child;
  final Color? borderColor;

  const RiderAppCard({super.key, required this.child, this.borderColor});

  @override
  Widget build(BuildContext context) => MobilityCard(borderColor: borderColor, child: child);
}
