import 'dart:async';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../core/data/countries_data.dart';

class LocationResult {
  final CountryData country;
  final CityData? city;
  final String rawCity;

  const LocationResult({
    required this.country,
    required this.city,
    required this.rawCity,
  });

  String get displayCity => city?.nameRu ?? rawCity;
  String get displayCityEn => city?.nameEn ?? rawCity;
  String get displayCountry => country.nameRu;
}

enum LocationError {
  permissionDenied,
  permissionDeniedForever,
  notFound,
  unknown,
}

class LocationService {
  /// Detects location automatically:
  /// 1. Tries GPS first (real device)
  /// 2. Falls back to IP geolocation (works on emulator too)
  static Future<LocationResult> detectCurrentLocation() async {
    // Try GPS first
    try {
      final result = await _fromGps();
      return result;
    } catch (_) {
      // GPS failed → try IP geolocation
    }

    // Fallback: IP-based geolocation
    try {
      final result = await _fromIp();
      return result;
    } catch (_) {
      throw LocationError.notFound;
    }
  }

  // ── GPS detection ──────────────────────────────────────────────────────────

  static Future<LocationResult> _fromGps() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw LocationError.notFound;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) throw LocationError.permissionDenied;
    }
    if (permission == LocationPermission.deniedForever) throw LocationError.permissionDeniedForever;

    Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } on TimeoutException {
      throw LocationError.notFound;
    }

    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isEmpty) throw LocationError.notFound;

    final place = placemarks.first;
    return _buildResult(
      place.isoCountryCode ?? '',
      place.locality ?? place.subAdministrativeArea ?? '',
    );
  }

  // ── IP-based geolocation ───────────────────────────────────────────────────

  static Future<LocationResult> _fromIp() async {
    final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 5)));
    final response = await dio.get('http://ip-api.com/json?fields=countryCode,city,status');

    final data = response.data as Map<String, dynamic>;
    if (data['status'] != 'success') throw LocationError.notFound;

    final isoCode = data['countryCode'] as String? ?? '';
    final city = data['city'] as String? ?? '';

    return _buildResult(isoCode, city);
  }

  // ── Helper ─────────────────────────────────────────────────────────────────

  static LocationResult _buildResult(String isoCode, String rawCity) {
    final country = findCountryByCode(isoCode);
    if (country == null) throw LocationError.notFound;

    final city = rawCity.isNotEmpty ? findCityInCountry(country, rawCity) : null;
    return LocationResult(country: country, city: city, rawCity: rawCity);
  }
}
