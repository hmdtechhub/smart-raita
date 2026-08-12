import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/weather_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';

/// Replaces WeatherFragment. Shows current conditions + a 5-day outlook for
/// the farmer's real device location (with a clear fallback banner when
/// permission/GPS isn't available).
class WeatherScreen extends StatefulWidget {
  final bool embedded;
  const WeatherScreen({super.key, this.embedded = false});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();
    final body = _buildBody(context, weather);
    if (widget.embedded) return body;
    return Scaffold(appBar: AppBar(title: const Text('Weather')), body: body);
  }

  Widget _buildBody(BuildContext context, WeatherProvider weather) {
    if (weather.status == WeatherLoadStatus.loading || weather.status == WeatherLoadStatus.idle) {
      return const LoadingView(message: 'Reading your location & fetching live weather…');
    }

    if (weather.status == WeatherLoadStatus.error || weather.current == null) {
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Weather unavailable right now',
        subtitle: weather.errorMessage ?? 'Please check your internet connection and try again.',
        action: ElevatedButton(onPressed: () => weather.load(), child: const Text('Retry')),
      );
    }

    final current = weather.current!;
    return RefreshIndicator(
      onRefresh: weather.load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (weather.locationNotice != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(weather.locationNotice!, style: TextStyle(color: Colors.amber.shade900, fontSize: 12.5))),
                ],
              ),
            ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primaryGreen, AppColors.primaryGreenDark]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(weather.usingDeviceLocation ? Icons.my_location : Icons.location_on_outlined, color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    Text(weather.resolvedLocationLabel, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                Icon(current.condition.materialIcon, color: Colors.white, size: 64),
                Text('${current.main.temp.round()}°C', style: const TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.bold)),
                Text(current.condition.description, style: const TextStyle(color: Colors.white, fontSize: 15)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statChip(Icons.water_drop_outlined, '${current.main.humidity.round()}%', 'Humidity'),
                    _statChip(Icons.air_rounded, '${current.wind.speed.toStringAsFixed(1)} m/s', 'Wind'),
                    _statChip(Icons.thermostat_outlined, '${current.main.tempMin.round()}° / ${current.main.tempMax.round()}°', 'Min / Max'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('5-Day Outlook', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...weather.dailyEntries.map((entry) {
            final dayLabel = DateFormat('EEE, MMM d').format(entry.dateTime);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(dayLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
                    Icon(entry.condition.materialIcon, color: AppColors.primaryGreen, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: Text(entry.condition.main, style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
                    ),
                    Text('${entry.main.temp.round()}°C', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Text(
            'Weather data from OpenWeatherMap, based on your device location when permission is granted.',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
      ],
    );
  }
}
