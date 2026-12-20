import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/reminder.dart';
import '../core/service_locator.dart';
import '../services/reminder_storage.dart';
import '../tools/base_tool.dart';
import 'reminder_tool.g.dart';

class ReminderTool extends AgentTool {
  @override
  String get name => 'reminder';
  @override
  bool get readOnly => false;

  @override
  String get description => reminderToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'title': {'type': 'string', 'description': 'Reminder title'},
      'message': {'type': 'string', 'description': 'Reminder message'},
      'delay_seconds': {
        'type': 'number',
        'description': 'Delay in seconds. E.g. 60 = 1 minute, 300 = 5 minutes, 600 = 10 minutes, 3600 = 1 hour',
      },
      'delay_minutes': {
        'type': 'number',
        'description': 'Delay in minutes (use this if delay_seconds is awkward). E.g. 1, 5, 10, 30, 60',
      },
    },
    'required': ['title', 'message'],
  };

  bool _channelCreated = false;

  Future<void> _ensureChannel() async {
    if (_channelCreated) return;
    final plugin = FlutterLocalNotificationsPlugin();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await plugin.initialize(
      settings: const InitializationSettings(android: android),
    );
    const channel = AndroidNotificationChannel(
      'agent_reminders',
      'Agent reminder',
      description: 'Scheduled reminder created by an agent',
      importance: Importance.max,
    );
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    _channelCreated = true;
  }

  Future<String> _checkExactAlarmPermission() async {
    try {
      final plugin = FlutterLocalNotificationsPlugin();
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return 'ok';
      final granted = await android.requestExactAlarmsPermission();
      if (granted == false) {
        return 'Exact alarm permission is not enabled. Open System settings > Apps > this app > Permissions, enable "Alarms & reminders", then try again.';
      }
      return 'ok';
    } catch (e) {
      return 'Failed to check exact alarm permission: $e';
    }
  }

  Future<bool> _checkNotificationPermission() async {
    var status = await Permission.notification.status;
    if (status.isDenied || status.isPermanentlyDenied) {
      status = await Permission.notification.request();
    }
    return status.isGranted;
  }

  static Future<void> cancelReminder(String id) async {
    final nativeChannel = const MethodChannel('com.example/reminder');
    await nativeChannel.invokeMethod('cancel', {'id': id.hashCode.abs()});
    await getIt<ReminderStorage>().remove(id);
  }

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    await _ensureChannel();

    final hasNotifPerm = await _checkNotificationPermission();
    if (!hasNotifPerm) {
      return 'Notification permission is not enabled, so the reminder cannot be created. Allow notifications for this app in System settings.';
    }

    final alarmCheck = await _checkExactAlarmPermission();
    if (alarmCheck != 'ok') return alarmCheck;

    final title = args['title'] as String?;
    final message = args['message'] as String?;
    final delaySecondsRaw = args['delay_seconds'];
    final delayMinutesRaw = args['delay_minutes'];

    if (title == null || message == null) return 'Error: please provide a reminder title and message';

    int delaySeconds;
    if (delayMinutesRaw != null &&
        (delayMinutesRaw is num) &&
        delayMinutesRaw > 0) {
      delaySeconds = (delayMinutesRaw.toDouble() * 60).toInt();
    } else if (delaySecondsRaw != null &&
        (delaySecondsRaw is num) &&
        delaySecondsRaw > 0) {
      delaySeconds = delaySecondsRaw.toInt();
    } else {
      return 'Error: the delay must be greater than 0. Provide delay_seconds or delay_minutes';
    }
    if (delaySeconds > 86400) return 'Error: the reminder time cannot exceed 24 hours';

    try {
      final id = const Uuid().v4();
      final notificationId = id.hashCode.abs();

      final nativeChannel = const MethodChannel('com.example/reminder');
      await nativeChannel.invokeMethod('schedule', {
        'id': notificationId,
        'title': title,
        'message': message,
        'delaySeconds': delaySeconds,
      });

      await getIt<ReminderStorage>().add(
        Reminder(
          id: id,
          title: title,
          message: message,
          scheduledTime: DateTime.now().add(Duration(seconds: delaySeconds)),
        ),
      );

      final minutes = delaySeconds ~/ 60;
      final seconds = delaySeconds % 60;
      return 'Reminder created: $title\nMessage: $message\nWill be delivered in ${minutes > 0 ? '$minutes min ' : ''}${seconds > 0 ? '$seconds s' : ''}';
    } catch (e) {
      return 'Failed to create reminder: $e';
    }
  }
}
