import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

typedef NotificationRouter = void Function(RemoteMessage message);

class LocalNotificationMessage {
  LocalNotificationMessage({
    required this.id,
    required this.title,
    required this.body,
    this.payload = const <String, String>{},
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final int id;
  final String title;
  final String body;
  final Map<String, String> payload;
  final DateTime createdAt;
}

class NotificationService {
  NotificationService({FirebaseMessaging? messaging})
    : _messaging =
          messaging ?? (Firebase.apps.isNotEmpty ? FirebaseMessaging.instance : null);

  final FirebaseMessaging? _messaging;

  final StreamController<RemoteMessage> _foregroundController =
      StreamController<RemoteMessage>.broadcast();
  final StreamController<RemoteMessage> _openedController =
      StreamController<RemoteMessage>.broadcast();
  final StreamController<LocalNotificationMessage> _localController =
      StreamController<LocalNotificationMessage>.broadcast();
  final Map<int, Timer> _scheduledLocalTimers = <int, Timer>{};

  Stream<RemoteMessage> get onForegroundMessage => _foregroundController.stream;
  Stream<RemoteMessage> get onNotificationOpened => _openedController.stream;
  Stream<LocalNotificationMessage> get onLocalNotification =>
      _localController.stream;

  Future<void> initialize({
    NotificationRouter? onForeground,
    NotificationRouter? onOpened,
  }) async {
    if (_messaging == null) {
      return;
    }

    await requestPermission();

    FirebaseMessaging.onMessage.listen((message) {
      _foregroundController.add(message);
      if (onForeground != null) {
        onForeground(message);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _openedController.add(message);
      if (onOpened != null) {
        onOpened(message);
      }
    });

    final initialMessage = await _messaging!.getInitialMessage();
    if (initialMessage != null) {
      _openedController.add(initialMessage);
      if (onOpened != null) {
        onOpened(initialMessage);
      }
    }
  }

  Future<NotificationSettings?> requestPermission() {
    if (_messaging == null) {
      return Future.value(null);
    }
    return _messaging!.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

Future<String?> getToken() async {
  return await _messaging!.getToken();
}
  Future<void> subscribeToTopic(String topic) async {
    if (_messaging == null) {
      return;
    }
    await _messaging!.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    if (_messaging == null) {
      return;
    }
    await _messaging!.unsubscribeFromTopic(topic);
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    Map<String, String> payload = const <String, String>{},
  }) async {
    _localController.add(
      LocalNotificationMessage(
        id: id,
        title: title,
        body: body,
        payload: payload,
      ),
    );
  }

  Future<void> scheduleLocalNotification({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    Map<String, String> payload = const <String, String>{},
  }) async {
    _scheduledLocalTimers[id]?.cancel();
    final duration = when.difference(DateTime.now());
    if (duration.isNegative) {
      await showLocalNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
      );
      return;
    }

    _scheduledLocalTimers[id] = Timer(duration, () {
      showLocalNotification(id: id, title: title, body: body, payload: payload);
      _scheduledLocalTimers.remove(id);
    });
  }

  Future<void> cancelLocalNotification(int id) async {
    _scheduledLocalTimers[id]?.cancel();
    _scheduledLocalTimers.remove(id);
  }

  Future<void> cancelAllLocalNotifications() async {
    for (final timer in _scheduledLocalTimers.values) {
      timer.cancel();
    }
    _scheduledLocalTimers.clear();
  }

  void dispose() {
    for (final timer in _scheduledLocalTimers.values) {
      timer.cancel();
    }
    _scheduledLocalTimers.clear();
    _localController.close();
    _foregroundController.close();
    _openedController.close();
  }
}
