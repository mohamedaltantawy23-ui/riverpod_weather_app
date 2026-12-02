import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/city.dart';
import '../providers/weather_providers.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  IconData _getWeatherIcon(double temp) {
    if (temp >= 28) {
      return Icons.wb_sunny; // Hot
    } else if (temp >= 18) {
      return Icons.cloud_queue; // Mild
    } else {
      return Icons.ac_unit; // Cold
    }
  }

  Color _getWeatherColor(double temp) {
    if (temp >= 28) {
      return Colors.orange;
    } else if (temp >= 18) {
      return Colors.teal;
    } else {
      return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCity = ref.watch(selectedCityProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riverpod Weather'),
        centerTitle: true,
        actions: [
          // Bonus: Refresh button
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(weatherProvider);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // City Selector Buttons (Part 2)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: availableCities.map((city) {
                final isSelected = city.name == selectedCity.name;
                return ChoiceChip(
                  label: Text(city.name),
                  selected: isSelected,
                  onSelected: (_) {
                    ref.read(selectedCityProvider.notifier).selectCity(city);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Weather Display Card
            Expanded(
              child: Center(
                child: weatherAsync.when(
                  // 1. Loading State
                  loading: () => const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Fetching live weather...'),
                    ],
                  ),

                  // 2. Data State
                  data: (weather) {
                    final icon = _getWeatherIcon(weather.temperature);
                    final color = _getWeatherColor(weather.temperature);

                    return Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 32,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Selected City Name above Temperature
                            Text(
                              selectedCity.name,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Bonus: Temperature-dependent icon
                            Icon(icon, size: 72, color: color),
                            const SizedBox(height: 16),

                            Text(
                              '${weather.temperature.toStringAsFixed(1)} °C',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.air, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  'Wind: ${weather.windSpeed.toStringAsFixed(1)} km/h',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },

                  // 3. Error State + Bonus "Try again" button
                  error: (error, stackTrace) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off,
                        size: 64,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Could not load weather.\nPlease check your internet connection.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          ref.invalidate(weatherProvider);
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
