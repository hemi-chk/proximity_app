import 'dart:math';

/// Estimates distance (metres) from RSSI using the curve-fit model
/// from the assessment (Annexure II).
///
/// [txPower] is the calibrated RSSI at 1 m, broadcast in the iBeacon packet.
class DistanceCalculator {
  const DistanceCalculator();

  /// Returns -1 when the reading is unusable (RSSI 0 or TX power 0).
  double calculate({required double rssi, required int txPower}) {
    if (rssi == 0 || txPower == 0) return -1;

    final ratio = rssi / txPower;

    // Closer than 1 m: signal is stronger than the 1 m reference.
    if (ratio < 1.0) return pow(ratio, 10).toDouble();

    // 1 m or further: empirical curve fit.
    return 0.89976 * pow(ratio, 7.7095) + 0.111;
  }
}
