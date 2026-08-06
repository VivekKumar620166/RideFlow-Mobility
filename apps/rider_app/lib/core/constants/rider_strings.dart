import 'package:core_network/core_network.dart';

class RiderStrings {
  RiderStrings._();

  static const String appTitle = 'RideFlow Rider';
  static const String quoteAction = 'Fetch OSRM Route Quote';
  static const String bookAction = 'Confirm Ride Booking';
  static const String cancelRideAction = 'Cancel Ride';
  static const String payAction = 'Complete UPI Test Payment';
  static const String resetAction = 'New Ride';
  static const String applyPromoAction = 'Apply';
  static const String promoHint = 'Promo code (e.g. SAVE20)';
  static const String fareBreakdownHeader = 'Estimated Fare Breakdown';
  static const String baseFareLabel = 'Base Fare';
  static const String distanceFareLabel = 'Distance Charge';
  static const String timeFareLabel = 'Ride Time Charge';
  static const String tierAdjustmentLabel = 'Vehicle Tier Adj.';
  static const String promoDiscountLabel = 'Promo Discount';
  static const String totalFareLabel = 'Payable Fare';
  static const String tierAutoLabel = 'Auto';
  static const String tierMiniLabel = 'Mini';
  static const String tierSedanLabel = 'Sedan';
  static const String rateDriverHeader = 'Rate Your Trip';
  static const String ratingRecordedPrefix = 'Rated: ';
  static const String statusIdle = 'Select pickup and dropoff';
  static const String statusQuoted = 'Route Ready';
  static const String statusSearching = 'Matching nearby driver...';
  static const String statusAssigned = 'Driver en route';
  static const String statusInTrip = 'Trip in progress';
  static const String statusPaid = 'Ride Completed & Paid';
  static const String recentTripsHeader = 'Recent Rides';
  static const String noTripsYet = 'No completed trips yet in this session.';
  static const String spoofWarningBanner = 'Suspicious GPS velocity jump detected';

  static String ratingChipLabel(int stars) => '${stars}★';
}

class RiderRoutePresets {
  RiderRoutePresets._();

  static const String defaultPickupName = 'Indiranagar';
  static const GeoPoint defaultPickupPoint = GeoPoint(12.9784, 77.6408);
  static const String defaultDropoffName = 'Koramangala';
  static const GeoPoint defaultDropoffPoint = GeoPoint(12.9352, 77.6245);
  static const GeoPoint defaultDriverStart = GeoPoint(12.9716, 77.5946);
}
