import '../entities/beacon_entity.dart';

/// How the app tells the user about proximity events.
/// The Bloc decides WHEN; implementations decide HOW (notification, sound, ...).
abstract class ProximityNotifier {
  Future<void> initialize();

  /// A known beacon was detected (it wasn't in range before).
  Future<void> beaconDetected(BeaconEntity beacon);

  /// A beacon came within the alert distance.
  Future<void> withinRange(BeaconEntity beacon);
}
