import 'package:dio/dio.dart';
import '../tools/base_tool.dart';
import 'weather_tool.g.dart';

class WeatherTool extends AgentTool {
  @override
  String get name => 'weather';

  @override
  String get description => weatherToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'city': {'type': 'string', 'description': 'City name, e.g. "Beijing", "Shanghai", "Guangzhou" (the AMap/Gaode service covers cities in China)'},
      'days': {
        'type': 'integer',
        'description': 'Day offset: 0 = today (current weather), 1 = tomorrow, up to 3. Default 0',
        'minimum': 0,
        'maximum': 3,
      },
      'units': {
        'type': 'string',
        'description': 'Temperature unit: metric (Celsius), imperial (Fahrenheit). Default metric',
      },
    },
    'required': ['city'],
  };

  final String? apiKey;

  WeatherTool({this.apiKey});

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    if (apiKey == null || apiKey!.isEmpty) {
      return 'The weather tool requires an AMap (Gaode) Web Service API key to be configured';
    }
    final city = args['city'] as String?;
    if (city == null || city.isEmpty) return 'Error: please provide a city name';
    final units = args['units'] as String? ?? 'metric';
    final days = (args['days'] as int?)?.clamp(0, 3) ?? 0;

    try {
      final response = await _dio.get(
        'https://restapi.amap.com/v3/weather/weatherInfo',
        queryParameters: {
          'key': apiKey,
          'city': city,
          'extensions': days == 0 ? 'base' : 'all',
        },
      );

      final data = response.data as Map<String, dynamic>?;
      if (data == null) return 'The weather service returned invalid data';

      final status = data['status']?.toString();
      if (status != '1') {
        final info = data['info']?.toString();
        return 'Weather query failed: ${_gaodeError(info)}';
      }

      if (days == 0) {
        return _formatCurrent(data, city, units);
      } else {
        return _formatForecast(data, city, units, days);
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final reason = code == null
          ? 'network connection failed'
          : code >= 500
          ? 'AMap service error'
          : 'request error';
      return 'Weather service unavailable: $reason (${code ?? 'no response'})';
    } catch (e) {
      return 'Weather query error: $e';
    }
  }

  double _toFahrenheit(double c) => c * 9 / 5 + 32;

  String _formatTemp(String? celsius, String units) {
    if (celsius == null) return '-';
    final c = double.tryParse(celsius);
    if (c == null) return celsius;
    if (units == 'imperial') {
      return '${_toFahrenheit(c).toStringAsFixed(1)}°F';
    }
    return '$celsius°C';
  }

  String _formatCurrent(Map<String, dynamic> data, String city, String units) {
    final lives = (data['lives'] as List<dynamic>?)
        ?.cast<Map<String, dynamic>>();
    if (lives == null || lives.isEmpty) {
      return 'No live weather data found for $city';
    }
    final live = lives.first;
    return '''$city - Current weather
Weather: ${live['weather']}
Temperature: ${_formatTemp(live['temperature']?.toString(), units)}
Humidity: ${live['humidity']}%
Wind direction: ${live['winddirection']}
Wind power: ${live['windpower']} level
Reported at: ${live['reporttime']}''';
  }

  String _formatForecast(
    Map<String, dynamic> data,
    String city,
    String units,
    int days,
  ) {
    final forecasts = (data['forecasts'] as List<dynamic>?)
        ?.cast<Map<String, dynamic>>();
    if (forecasts == null || forecasts.isEmpty) {
      return 'No forecast data found for $city';
    }
    final casts = (forecasts.first['casts'] as List<dynamic>?)
        ?.cast<Map<String, dynamic>>();
    if (casts == null || casts.isEmpty) {
      return 'No forecast data found for $city';
    }
    if (days >= casts.length) {
      return 'Only forecasts up to ${casts.length - 1} days ahead are supported';
    }
    final day = casts[days];
    final label = days == 1
        ? 'tomorrow'
        : days == 2
        ? 'the day after tomorrow'
        : 'in $days days';
    return '''$city - ${day['date']} $label
Weather: day ${day['dayweather']} / night ${day['nightweather']}
Temperature: ${_formatTemp(day['nighttemp']?.toString(), units)} ~ ${_formatTemp(day['daytemp']?.toString(), units)}
Wind direction: day ${day['daywind']} / night ${day['nightwind']}
Wind power: day ${day['daypower']} level / night ${day['nightpower']} level''';
  }

  String _gaodeError(String? info) {
    final map = {
      'INVALID_USER_KEY': 'invalid API key',
      'USERKEY_PLAT_NOMATCH': 'API key does not match the platform',
      'INSUFFICIENT_PRIVILEGES': 'API key has no weather API permission',
      'INVALID_PARAMS': 'invalid request parameters',
      'DAILY_QUERY_OVER_LIMIT': 'daily call quota exceeded',
      'QPS_HAS_EXCEEDED_THE_LIMIT': 'too many requests',
    };
    return map[info] ?? 'service error (${info ?? 'unknown error'})';
  }
}
