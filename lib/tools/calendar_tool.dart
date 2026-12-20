import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../tools/base_tool.dart';
import 'calendar_query_tool.g.dart';
import 'calendar_add_tool.g.dart';
import 'calendar_delete_tool.g.dart';

/// 日历工具。
///
/// 原 `calendar`（带 action 参数）已拆分为 3 个独立工具，各自独占调用配额：
/// - [CalendarQueryTool] 查看日程
/// - [CalendarAddTool]   添加日程
/// - [CalendarDeleteTool] 删除日程
abstract class _CalendarBase extends AgentTool {
  static const _channel = MethodChannel('com.example/calendar');

  Future<bool> _ensurePerm() async {
    var s = await Permission.calendarFullAccess.status;
    if (s.isDenied || s.isPermanentlyDenied) {
      s = await Permission.calendarFullAccess.request();
    }
    return s.isGranted;
  }

  @override
  bool get readOnly => false;

  Future<String> query(Map<String, dynamic> args) async {
    final s = (args['start_ms'] as num?)?.toInt() ??
        DateTime.now()
            .subtract(const Duration(days: 1))
            .millisecondsSinceEpoch
            .toInt();
    final e = (args['end_ms'] as num?)?.toInt() ??
        DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch.toInt();
    return await _channel.invokeMethod<String>('query', {
          'startMs': s,
          'endMs': e,
        }) ??
        'Query failed';
  }

  Future<String> add(Map<String, dynamic> args) async {
    final t = args['title'] as String?;
    if (t == null || t.isEmpty) return 'Error: please provide an event title';
    int s, e;
    final ds = args['date'] as String?;
    final ts = args['time'] as String?;
    if (ds != null && ds.isNotEmpty) {
      try {
        final dt = DateTime.parse('${ds}T${ts ?? '09:00'}:00');
        s = dt.millisecondsSinceEpoch;
        e = dt.add(const Duration(hours: 1)).millisecondsSinceEpoch;
      } catch (_) {
        return 'Invalid date format. Use YYYY-MM-DD, e.g. 2026-06-15';
      }
    } else {
      s = (args['start_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch.toInt();
      e = (args['end_ms'] as num?)?.toInt() ?? s + 3600000;
    }
    return await _channel.invokeMethod<String>('add', {
          'title': t,
          'description': args['description'] ?? '',
          'startMs': s,
          'endMs': e,
        }) ??
        'Add failed';
  }

  Future<String> remove(Map<String, dynamic> args) async {
    final id = (args['event_id'] as num?)?.toInt();
    if (id == null) return 'Error: please provide an event ID';
    return await _channel.invokeMethod<String>('delete', {'id': id}) ?? 'Delete failed';
  }
}

/// 查看一段时间内的日历日程。
class CalendarQueryTool extends _CalendarBase {
  @override
  String get name => 'calendar_query';
  @override
  String get description => calendarQueryToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'start_ms': {'type': 'number', 'description': 'Start time as a millisecond timestamp'},
      'end_ms': {'type': 'number', 'description': 'End time as a millisecond timestamp, default 7 days after start'},
      'date': {
        'type': 'string',
        'description': 'Date YYYY-MM-DD, e.g. 2026-06-15. Preferred over the timestamp parameters',
      },
      'time': {'type': 'string', 'description': 'Time HH:MM, e.g. 10:00. Default 09:00'},
    },
    'required': <String>[],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    if (!await _ensurePerm()) return 'Calendar permission is not enabled. Allow calendar access for this app in System settings.';
    try {
      return await query(args);
    } catch (e) {
      return 'Calendar operation failed: $e';
    }
  }
}

/// 添加一条日历日程。
class CalendarAddTool extends _CalendarBase {
  @override
  String get name => 'calendar_add';
  @override
  String get description => calendarAddToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'title': {'type': 'string', 'description': 'Event title'},
      'description': {'type': 'string', 'description': 'Event description (optional)'},
      'start_ms': {'type': 'number', 'description': 'Start time as a millisecond timestamp'},
      'end_ms': {'type': 'number', 'description': 'End time as a millisecond timestamp, default 1 hour after start'},
      'date': {
        'type': 'string',
        'description': 'Date YYYY-MM-DD, e.g. 2026-06-15. Preferred over the timestamp parameters',
      },
      'time': {'type': 'string', 'description': 'Time HH:MM, e.g. 10:00. Default 09:00'},
    },
    'required': ['title'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    if (!await _ensurePerm()) return 'Calendar permission is not enabled. Allow calendar access for this app in System settings.';
    try {
      return await add(args);
    } catch (e) {
      return 'Calendar operation failed: $e';
    }
  }
}

/// 删除一条日历日程。
class CalendarDeleteTool extends _CalendarBase {
  @override
  String get name => 'calendar_delete';
  @override
  String get description => calendarDeleteToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'event_id': {'type': 'number', 'description': 'Event ID'},
    },
    'required': ['event_id'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    if (!await _ensurePerm()) return 'Calendar permission is not enabled. Allow calendar access for this app in System settings.';
    try {
      return await remove(args);
    } catch (e) {
      return 'Calendar operation failed: $e';
    }
  }
}
