import 'package:flutter/material.dart';

/// Dart port of the original Weather.kt / WeatherMain.kt / WeatherWind.kt /
/// WeatherList.kt / WeatherRootList.kt, deserialized straight from the
/// OpenWeatherMap `/data/2.5/forecast` response.
class WeatherCondition {
  final String main;
  final String description;
  final String icon;

  const WeatherCondition({this.main = '', this.description = '', this.icon = ''});

  factory WeatherCondition.fromJson(Map<String, dynamic> json) => WeatherCondition(
        main: json['main'] as String? ?? '',
        description: json['description'] as String? ?? '',
        icon: json['icon'] as String? ?? '01d',
      );

  /// OpenWeatherMap icon code -> Material icon, so the UI stays a clean,
  /// consistent icon set on every platform instead of relying on emoji
  /// glyphs (which render inconsistently across Android/web fonts).
  IconData get materialIcon {
    if (icon.startsWith('01')) return Icons.wb_sunny_rounded;
    if (icon.startsWith('02')) return Icons.wb_cloudy_outlined;
    if (icon.startsWith('03') || icon.startsWith('04')) return Icons.cloud_rounded;
    if (icon.startsWith('09') || icon.startsWith('10')) return Icons.grain_rounded;
    if (icon.startsWith('11')) return Icons.thunderstorm_rounded;
    if (icon.startsWith('13')) return Icons.ac_unit_rounded;
    if (icon.startsWith('50')) return Icons.cloud_queue_rounded;
    return Icons.thermostat_rounded;
  }
}

class WeatherMainInfo {
  final double temp;
  final double humidity;
  final double tempMin;
  final double tempMax;

  const WeatherMainInfo({
    required this.temp,
    required this.humidity,
    required this.tempMin,
    required this.tempMax,
  });

  factory WeatherMainInfo.fromJson(Map<String, dynamic> json) => WeatherMainInfo(
        temp: (json['temp'] as num?)?.toDouble() ?? 0,
        humidity: double.tryParse(json['humidity']?.toString() ?? '') ?? (json['humidity'] as num?)?.toDouble() ?? 0,
        tempMin: double.tryParse(json['temp_min']?.toString() ?? '') ?? (json['temp_min'] as num?)?.toDouble() ?? 0,
        tempMax: double.tryParse(json['temp_max']?.toString() ?? '') ?? (json['temp_max'] as num?)?.toDouble() ?? 0,
      );
}

class WeatherWindInfo {
  final double speed;
  const WeatherWindInfo({this.speed = 0});

  factory WeatherWindInfo.fromJson(Map<String, dynamic> json) =>
      WeatherWindInfo(speed: (json['speed'] as num?)?.toDouble() ?? 0);
}

class ForecastEntry {
  final WeatherMainInfo main;
  final List<WeatherCondition> weather;
  final String dtTxt;
  final WeatherWindInfo wind;

  const ForecastEntry({
    required this.main,
    required this.weather,
    required this.dtTxt,
    required this.wind,
  });

  WeatherCondition get condition => weather.isNotEmpty ? weather.first : const WeatherCondition();

  DateTime get dateTime => DateTime.tryParse(dtTxt) ?? DateTime.now();

  factory ForecastEntry.fromJson(Map<String, dynamic> json) => ForecastEntry(
        main: WeatherMainInfo.fromJson((json['main'] as Map).cast<String, dynamic>()),
        weather: (json['weather'] as List? ?? [])
            .map((e) => WeatherCondition.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        dtTxt: json['dt_txt'] as String? ?? '',
        wind: WeatherWindInfo.fromJson((json['wind'] as Map?)?.cast<String, dynamic>() ?? const {}),
      );
}

class WeatherForecast {
  final List<ForecastEntry> list;
  final String cityName;

  const WeatherForecast({required this.list, this.cityName = ''});

  factory WeatherForecast.fromJson(Map<String, dynamic> json) => WeatherForecast(
        list: (json['list'] as List? ?? [])
            .map((e) => ForecastEntry.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        cityName: (json['city'] as Map?)?['name'] as String? ?? '',
      );
}
