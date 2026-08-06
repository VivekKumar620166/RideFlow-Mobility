import 'package:core_location/core_location.dart';
import 'package:core_network/core_network.dart';
import 'package:flutter/material.dart';
import 'package:utils/utils.dart';
import '../../../../shared/widgets/rider_app_card.dart';

class RouteMapCard extends StatelessWidget {
  final String routeLabel;
  final String stageLabel;
  final RouteQuote? quote;
  final LocationFix? driverFix;

  const RouteMapCard({
    super.key,
    required this.routeLabel,
    required this.stageLabel,
    required this.quote,
    required this.driverFix,
  });

  @override
  Widget build(BuildContext context) {
    return RiderAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(routeLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
              StatusPill(
                label: stageLabel,
                backgroundColor: AppColors.successGreenBg,
                textColor: AppColors.successGreen,
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spaceMd),
          SizedBox(
            height: AppDimens.mapHeight,
            child: CustomPaint(
              painter: _RoutePolylinePainter(quote: quote, driver: driverFix),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutePolylinePainter extends CustomPainter {
  final RouteQuote? quote;
  final LocationFix? driver;

  _RoutePolylinePainter({required this.quote, required this.driver});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = AppColors.bgDark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppDimens.radiusChip)),
      bgPaint,
    );
    final pts = quote?.polyline ?? const [];
    if (pts.length < 2) return;

    final path = Path()..moveTo(24, size.height - 28);
    path.quadraticBezierTo(size.width * 0.5, size.height * 0.2, size.width - 24, 28);

    final routePaint = Paint()
      ..color = AppColors.primaryIndigo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, routePaint);

    canvas.drawCircle(Offset(24, size.height - 28), 6, Paint()..color = AppColors.successGreen);
    canvas.drawCircle(Offset(size.width - 24, 28), 6, Paint()..color = AppColors.dangerRed);
  }

  @override
  bool shouldRepaint(covariant _RoutePolylinePainter oldDelegate) =>
      oldDelegate.quote != quote || oldDelegate.driver != driver;
}
