import 'package:flutter/foundation.dart';
import '../models/weather.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

enum WeatherLoadStatus { idle, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  WeatherProvider({WeatherService? service, LocationService? location})
      : _service = service ?? WeatherService(),
        _location = location ?? LocationService();

  final WeatherService _service;
  final LocationService _location;

  WeatherForecast? forecast;
  WeatherLoadStatus status = WeatherLoadStatus.idle;
  String? errorMessage;

  /// Set when the device's real GPS location couldn't be used, so the UI
  /// can show a small "showing weather for a default location" banner.
  String? locationNotice;
  bool usingDeviceLocation = false;
  String resolvedLocationLabel = '';

  Future<void> load() async {
    status = WeatherLoadStatus.loading;
    errorMessage = null;
    locationNotice = null;
    usingDeviceLocation = false;
    resolvedLocationLabel = '';
    notifyListeners();

    try {
      final location = await _location.getCurrentLocation();
      usingDeviceLocation = location.isDeviceLocation;
      locationNotice = location.message;

      forecast = await _service.getForecast(
        lat: location.latitude.toString(),
        lon: location.longitude.toString(),
      );
      resolvedLocationLabel = forecast?.cityName.isNotEmpty == true
          ? forecast!.cityName
          : (location.isDeviceLocation ? 'Your current location' : 'Bengaluru, Karnataka');
      status = WeatherLoadStatus.loaded;
    } catch (e) {
      errorMessage = 'Could not fetch current-location weather. ${e.toString()}';
      status = WeatherLoadStatus.error;
    }
    notifyListeners();
  }

  /// The forecast list comes back in 3-hour steps; group into one
  /// representative entry per calendar day for a clean "5 day" view.
  List<ForecastEntry> get dailyEntries {
    if (forecast == null) return [];
    final Map<String, ForecastEntry> byDay = {};
    for (final entry in forecast!.list) {
      final key = '${entry.dateTime.year}-${entry.dateTime.month}-${entry.dateTime.day}';
      final existing = byDay[key];
      if (existing == null) {
        byDay[key] = entry;
      } else {
        final currentDiff = (entry.dateTime.hour - 12).abs();
        final existingDiff = (existing.dateTime.hour - 12).abs();
        if (currentDiff < existingDiff) byDay[key] = entry;
      }
    }
    return byDay.values.toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  ForecastEntry? get current => forecast != null && forecast!.list.isNotEmpty ? forecast!.list.first : null;
}
