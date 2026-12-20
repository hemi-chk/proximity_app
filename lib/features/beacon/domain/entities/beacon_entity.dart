import 'package:equatable/equatable.dart';

/// The app's own idea of a nearby beacon. No plugin types here.
class BeaconEntity extends Equatable {
  const BeaconEntity({
    required this.uuid,
    required this.major,
    required this.minor,
    required this.rssi,
    required this.distance,
  });

  final String uuid;
  final int major;
  final int minor;

  /// Smoothed RSSI (moving average).
  final double rssi;

  /// Estimated distance in metres, -1 if unknown.
  final double distance;

  /// Identity is UUID + major + minor (never the MAC address).
  String get id => '${uuid.toUpperCase()}:$major:$minor';

  bool isWithin(double metres) => distance >= 0 && distance <= metres;

  @override
  List<Object?> get props => [uuid, major, minor, rssi, distance];
}