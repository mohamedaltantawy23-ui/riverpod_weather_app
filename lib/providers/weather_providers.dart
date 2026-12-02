import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/city.dart';
import '../models/weather.dart';
import '../repo/weather_repo.dart';

// 1. Dio Provider
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

// 2. WeatherRepo Provider
final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  final dio = ref.watch(dioProvider);
  return WeatherRepo(dio);
});

// 3. Selected City Notifier & Provider (Part 2)
class CityNotifier extends Notifier<City> {
  @override
  City build() {
    // Default city is Cairo
    return availableCities.first;
  }

  void selectCity(City city) {
    state = city;
  }
}

final selectedCityProvider = NotifierProvider<CityNotifier, City>(() {
  return CityNotifier();
});

// 4. Weather FutureProvider (Automatically reloads when selectedCityProvider changes)
final weatherProvider = FutureProvider<Weather>((ref) async {
  final city = ref.watch(selectedCityProvider);
  final repo = ref.watch(weatherRepoProvider);
  return repo.getWeather(city.latitude, city.longitude);
});
