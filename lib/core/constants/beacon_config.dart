/// Which beacon the app watches for, and when to alert.
/// Matches the simulated iBeacon used during testing (nRF Connect Advertiser).
class BeaconConfig {
  const BeaconConfig._();

  static const knownUuid = 'E2C56DB5-DFFB-48D2-B060-D0F5A71096E0';
  static const regionId = 'blicq-known-beacons';

  /// Distance (metres) for the "you are within 5 m" message.
  static const alertDistance = 5.0;
}