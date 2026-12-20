/// A beacon reading produced by the wrapper, library-independent.
class ScannedBeacon {
  const ScannedBeacon({
    required this.proximityUuid,
    required this.major,
    required this.minor,
    required this.rssi,
    required this.smoothedRssi,
    required this.txPower,
    required this.distance,
  });

  final String proximityUuid;
  final int major;
  final int minor;

  /// Latest raw reading.
  final int rssi;

  /// Moving-average RSSI. Use this for decisions.
  final double smoothedRssi;

  /// Calibrated RSSI at 1 m (from the packet).
  final int txPower;

  /// Estimated distance in metres, from [smoothedRssi]. -1 if unknown.
  final double distance;

  /// Identity is UUID + major + minor, never the MAC address
  /// (Android randomises advertiser addresses).
  String get key => '${proximityUuid.toUpperCase()}:$major:$minor';
}
