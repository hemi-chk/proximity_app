/// Which beacons to look for. Null major/minor means "any".
class BeaconRegion {
  const BeaconRegion({
    required this.identifier,
    required this.proximityUuid,
    this.major,
    this.minor,
  });

  final String identifier;
  final String proximityUuid;
  final int? major;
  final int? minor;
}
