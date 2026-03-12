import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/location_service.dart';
export '../../services/location_service.dart' show LocationError;
import '../data/countries_data.dart';

const _kCityKey = 'savedCityName';
const _kCountryKey = 'savedCountryCode';

class LocationNotifier extends AsyncNotifier<LocationResult?> {
  @override
  Future<LocationResult?> build() async {
    // Try to restore from prefs first (instant)
    final prefs = await SharedPreferences.getInstance();
    final countryCode = prefs.getString(_kCountryKey);
    final cityName = prefs.getString(_kCityKey);

    if (countryCode != null) {
      final country = findCountryByCode(countryCode);
      if (country != null) {
        final city = cityName != null ? findCityInCountry(country, cityName) : null;
        return LocationResult(
          country: country,
          city: city,
          rawCity: cityName ?? '',
        );
      }
    }
    return null;
  }

  /// Trigger GPS detection and save result.
  /// Returns error message string if failed, null if success.
  Future<String?> detectFromGps() async {
    state = const AsyncLoading();
    try {
      final result = await LocationService.detectCurrentLocation();
      await _save(result);
      state = AsyncData(result);
      return null;
    } on LocationError catch (e) {
      state = const AsyncData(null);
      return switch (e) {
        LocationError.permissionDenied => 'Location permission denied',
        LocationError.permissionDeniedForever => 'Permission permanently denied. Enable in Settings.',
        LocationError.notFound => 'Could not determine location.',
        LocationError.unknown => 'Location error. Try again.',
      };
    } catch (_) {
      state = const AsyncData(null);
      return 'Location error. Try again.';
    }
  }

  /// Manually set location (from picker)
  Future<void> setLocation(CountryData country, CityData? city) async {
    final result = LocationResult(
      country: country,
      city: city,
      rawCity: city?.nameEn ?? '',
    );
    await _save(result);
    state = AsyncData(result);
  }

  Future<void> _save(LocationResult result) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCountryKey, result.country.code);
    await prefs.setString(_kCityKey, result.rawCity);
  }

  void clear() {
    state = const AsyncData(null);
    SharedPreferences.getInstance().then((p) {
      p.remove(_kCityKey);
      p.remove(_kCountryKey);
    });
  }
}

final locationProvider =
    AsyncNotifierProvider<LocationNotifier, LocationResult?>(
  LocationNotifier.new,
);
