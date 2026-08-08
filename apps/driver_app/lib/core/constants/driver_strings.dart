import 'package:core_network/core_network.dart';

class DriverStrings {
  DriverStrings._();

  static const String appTitle = 'RideFlow Driver';
  static const String tabDispatch = 'Dispatch';
  static const String tabEarnings = 'Earnings Ledger';
  static const String todayEarnings = 'Net Shift Earnings';
  static const String grossEarningsLabel = 'Gross Fares';
  static const String commissionLabel = 'Platform Fee (15%)';
  static const String withdrawableLabel = 'Withdrawable Balance';
  static const String withdrawCta = 'Instant UPI Payout';
  static const String payoutEmpty = 'Complete trips to build today\'s payout ledger.';
  static const String completedCountPrefix = 'Completed Trips: ';
  static const String goOnline = 'Go Online';
  static const String goOffline = 'Go Offline';
  static const String simulatePing = 'Simulate Incoming Ping';
  static const String acceptRide = 'Accept Ride';
  static const String completeRide = 'Complete Ride';
  static const String sampleRideId = 'RD-2041';
  static const String samplePickup = 'MG Road Metro';
  static const String sampleDropoff = 'HSR Sector 2';
  static const double samplePayoutInr = 245;
  static const double platformFeeRate = 0.15;
  static const GeoPoint initialDriverLocation = GeoPoint(12.9716, 77.5946);
}
