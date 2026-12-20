import 'dart:collection';

/// Smooths noisy RSSI readings with a per-beacon moving average,
/// so distance and proximity alerts don't flicker.
class RssiSmoother {
  RssiSmoother({this.windowSize = 5})
      : assert(windowSize > 0, 'windowSize must be positive');

  /// How many recent readings to average.
  final int windowSize;

  final Map<String, ListQueue<int>> _windows = {};

  /// Adds a reading for [beaconKey] and returns the smoothed RSSI.
  /// A reading of 0 means "no signal" on many devices, so it is ignored.
  /// Returns null if there is no valid reading yet.
  double? add(String beaconKey, int rssi) {
    final window = _windows.putIfAbsent(beaconKey, ListQueue<int>.new);

    if (rssi != 0) {
      window.addLast(rssi);
      if (window.length > windowSize) window.removeFirst();
    }

    if (window.isEmpty) return null;
    return window.reduce((a, b) => a + b) / window.length;
  }

  /// Clears history for one beacon, or for all beacons if [beaconKey] is null.
  void reset([String? beaconKey]) {
    if (beaconKey == null) {
      _windows.clear();
    } else {
      _windows.remove(beaconKey);
    }
  }
}
