import 'package:firebase_app_installations/firebase_app_installations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import '../entities/push_notification_entity.dart';

/// The notifications the backend pushes to the rider through Firebase Cloud Messaging.
/// They're shown by the system, the app only learns about them to react.
///
/// The backend sends them to the device's Firebase Installation ID (FID).
abstract interface class PushNotificationsService {
  /// Asks for the permission to show them, unless it was already given or refused. True when they're shown.
  Future<bool> requestPermission();

  /// Registers the device for the notifications, and returns its FID, null when it couldn't.
  Future<String?> register();

  /// The FID whenever Firebase registers the device again, e.g. with a new one, which the backend must be told.
  Stream<String> get registrations;

  /// Those that arrive while the app is open.
  Stream<PushNotificationEntity> get received;

  /// Those the rider taps, with the app in the background or closed.
  Stream<PushNotificationEntity> get opened;

  /// Whether the system shows them while the app is open as well, otherwise only the app can.
  bool get isShownWhileOpen;

  /// Stops this device from getting them, e.g. on logout.
  Future<void> unregister();
}

final class FirebasePushNotificationsService({
  required final FirebaseMessaging _messaging,
  required final FirebaseInstallations _installations
}) implements PushNotificationsService{
  /// iOS can register only once Apple gave the device its APNs token, which may still be on its way at launch.
  static const int _registerAttempts = 3;
  static const Duration _registerRetryDelay = Duration(seconds: 2);

  /// The one that opened the app is reported once, not again on every listen, e.g. after logging in again.
  bool _isInitialMessageRead = false;

  @override
  Future<bool> requestPermission() async{
    try{
      // iOS hides them while the app is open unless told otherwise, Android always does.
      await _messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
      final NotificationSettings settings = await _messaging.requestPermission();
      return settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional;
    }catch(_){
      return false;
    }
  }

  @override
  Future<String?> register() async{
    for(int attempt = 1; attempt <= _registerAttempts; attempt++){
      try{
        await _messaging.register();
        // Read here, since [registrations] may not report a device that was already registered.
        return await _installations.getId();
      }catch(_){
        if(attempt < _registerAttempts)
          await Future<void>.delayed(_registerRetryDelay);
      }
    }
    return null;
  }

  @override
  Stream<String> get registrations => _messaging.onRegistered;

  @override
  Stream<PushNotificationEntity> get received => FirebaseMessaging.onMessage.map<PushNotificationEntity>(_toEntity);

  @override
  Stream<PushNotificationEntity> get opened async*{
    // The tap that launched the closed app, which the stream below misses.
    if(!_isInitialMessageRead){
      _isInitialMessageRead = true;
      final RemoteMessage? initialMessage = await _messaging.getInitialMessage();
      if(initialMessage != null)
        yield _toEntity(initialMessage);
    }
    yield* FirebaseMessaging.onMessageOpenedApp.map<PushNotificationEntity>(_toEntity);
  }

  @override
  bool get isShownWhileOpen => defaultTargetPlatform == .iOS;

  @override
  Future<void> unregister() async{
    try{
      await _messaging.unregister();
    }catch(_){
      // Best effort, the backend stops sending to it once Firebase reports it unregistered.
    }
  }

  /// The backend puts the order's id in the message's data, whose values are always strings.
  PushNotificationEntity _toEntity(RemoteMessage message)
  => PushNotificationEntity(
    title: message.notification?.title,
    body: message.notification?.body,
    orderId: int.tryParse(message.data["orderId"]?.toString() ?? '')
  );
}
