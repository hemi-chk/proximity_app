/// Hardware and permission states the scanner can be in.
enum ScannerStatus {
  ready,
  bluetoothOff,
  locationServicesOff,
  permissionDenied,
  permissionPermanentlyDenied,

  /// Foreground scanning works, but "Always" location was refused,
  /// so background scanning is unavailable.
  backgroundPermissionDenied,
  unsupported,
}
