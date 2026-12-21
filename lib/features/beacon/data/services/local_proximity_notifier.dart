import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:proximity_app/core/constants/beacon_config.dart';
import 'package:proximity_app/features/beacon/domain/entities/beacon_entity.dart';
import 'package:proximity_app/features/beacon/domain/services/proximity_notifier.dart';

/// Shows local notifications, but only while the app is in the background.
/// In the foreground the dashboard already shows the same information.
class LocalProximityNotifier implements ProximityNotifier {
  LocalProximityNotifier(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'proximity_alerts',
      'Proximity alerts',
      channelDescription: 'Alerts when known beacons are detected or nearby',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  bool get _inBackground =>
      WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;

  @override
  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        // Permission is requested together with Bluetooth/Location instead.
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
  }

  @override
  Future<void> beaconDetected(BeaconEntity beacon) async {
    if (!_inBackground) return;
    await _show(
      id: beacon.id.hashCode,
      title: 'Known beacon detected',
      body: 'Beacon ${beacon.major}-${beacon.minor} is nearby '
          '(about ${beacon.distance.toStringAsFixed(1)} m away).',
    );
  }

  @override
  Future<void> withinRange(BeaconEntity beacon) async {
    if (!_inBackground) return;
    await _show(
      id: beacon.id.hashCode + 1,
      title: 'Within ${BeaconConfig.alertDistance.toStringAsFixed(0)} m',
      body: 'You are now within '
          '${BeaconConfig.alertDistance.toStringAsFixed(0)} m of beacon '
          '${beacon.major}-${beacon.minor}.',
    );
  }

  Future<void> _show({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details,
      );
    } catch (e) {
      // A failed notification must never break scanning.
      debugPrint('Notification failed: $e');
    }
  }
}
