/// Hardware/permission state, in the app's own words.
enum ScanStatus {
  ready,
  bluetoothOff,
  locationServicesOff,
  permissionDenied,
  permissionPermanentlyDenied,
  backgroundPermissionDenied,
  unsupported;

  /// Foreground scanning is possible in these states.
  bool get canScan => this == ready || this == backgroundPermissionDenied;
}