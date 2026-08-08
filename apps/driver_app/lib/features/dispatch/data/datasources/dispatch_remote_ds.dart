import '../../../../core/constants/driver_strings.dart';
import '../models/dispatch_model.dart';

abstract class DispatchRemoteDataSource {
  Future<IncomingDispatchModel> fetchIncomingOffer();
}

class MockDispatchRemoteDataSource implements DispatchRemoteDataSource {
  @override
  Future<IncomingDispatchModel> fetchIncomingOffer() async => const IncomingDispatchModel(
        rideId: DriverStrings.sampleRideId,
        pickupLabel: DriverStrings.samplePickup,
        dropoffLabel: DriverStrings.sampleDropoff,
        payoutInr: DriverStrings.samplePayoutInr,
      );
}
