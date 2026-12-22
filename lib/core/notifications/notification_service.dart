import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';

class AppNotification {
  final String title;
  final String body;
  final DateTime time;
  const AppNotification({
    required this.title,
    required this.body,
    required this.time,
  });
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _local = FlutterLocalNotificationsPlugin();
  bool _firebaseAvailable = false;
  String? _fcmToken;

  bool get firebaseAvailable => _firebaseAvailable;
  String? get fcmToken => _fcmToken;

  // In-app notification center storage
  final List<AppNotification> _inAppNotifs = [];
  final ValueNotifier<int> notifCount = ValueNotifier(0);

  List<AppNotification> get recentNotifications =>
      List.unmodifiable(_inAppNotifs.reversed.toList());

  void clearAll() {
    _inAppNotifs.clear();
    notifCount.value = 0;
  }

  static const _channelId = 'eva_smart_channel';
  static const _channelName = 'EVA Smart';

  Future<void> initialize() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _local.initialize(const InitializationSettings(android: androidInit));

    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: 'EVA Smart device status notifications',
            importance: Importance.high,
          ),
        );

    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      _fcmToken = await FirebaseMessaging.instance.getToken();
      _firebaseAvailable = true;

      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    } catch (_) {
      _firebaseAvailable = false;
    }
  }

  bool get _enabled {
    try {
      return Hive.box<dynamic>('preferences')
          .get('notifications_enabled', defaultValue: true) as bool;
    } catch (_) {
      return true;
    }
  }

  Future<void> showDeviceOffline(String deviceName) async {
    if (!_enabled) return;
    await _show(
      id: deviceName.hashCode & 0x7FFFFFFF,
      title: 'EVA Smart',
      body: '$deviceName went offline',
    );
  }

  Future<void> showDeviceStateChange(String deviceName, bool isOn) async {
    if (!_enabled) return;
    await _show(
      id: (deviceName.hashCode + (isOn ? 1 : 0)) & 0x7FFFFFFF,
      title: 'EVA Smart',
      body: '$deviceName turned ${isOn ? 'ON' : 'OFF'}',
    );
  }

  Future<void> showScheduleTriggered(String scheduleName, String? targetName, bool turnOn) async {
    if (!_enabled) return;
    final action = turnOn ? 'تشغيل' : 'إيقاف';
    final target = targetName != null ? ' — $targetName' : '';
    await _show(
      id: (scheduleName.hashCode ^ (turnOn ? 0x1 : 0x2)) & 0x7FFFFFFF,
      title: '⏰ $scheduleName',
      body: '$action$target',
    );
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    if (!_enabled) return;
    final n = message.notification;
    if (n == null) return;
    await _show(
      id: message.hashCode & 0x7FFFFFFF,
      title: n.title ?? 'EVA Smart',
      body: n.body ?? '',
    );
  }

  Future<void> _show({
    required int id,
    required String title,
    required String body,
  }) async {
    // Store in-app
    _inAppNotifs.add(AppNotification(title: title, body: body, time: DateTime.now()));
    if (_inAppNotifs.length > 50) _inAppNotifs.removeAt(0); // cap at 50
    notifCount.value = _inAppNotifs.length;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );
    await _local.show(id, title, body, details);
  }
}
