import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:unipp/core/utils/app_logger.dart';

class LocationService {
  /// Request location permission and return current position.
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Konum servisleri kapalı. Lütfen ayarlardan açın.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Konum izni reddedildi.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Konum izni kalıcı olarak reddedildi. Ayarlardan izin verin.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  /// Reverse geocode coordinates into a human-readable address.
  Future<String?> getAddressFromCoords(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return null;

      final p = placemarks.first;
      final parts = <String>[
        if (p.thoroughfare?.isNotEmpty == true) p.thoroughfare!,
        if (p.subLocality?.isNotEmpty == true) p.subLocality!,
        if (p.locality?.isNotEmpty == true) p.locality!,
        if (p.administrativeArea?.isNotEmpty == true) p.administrativeArea!,
      ];
      return parts.isNotEmpty ? parts.join(', ') : null;
    } catch (e) {
      AppLogger.error('Reverse geocoding failed: $e');
      return null;
    }
  }

  /// Forward geocode a query string into a list of locations.
  Future<List<Location>> searchPlaces(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      return await locationFromAddress(query);
    } catch (e) {
      AppLogger.error('Forward geocoding failed: $e');
      return [];
    }
  }

  /// Forward geocode returning placemarks with display names.
  Future<List<Placemark>> searchPlacemarks(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final locations = await locationFromAddress(query);
      if (locations.isEmpty) return [];

      // Reverse geocode first result to get placemark info
      final first = locations.first;
      return placemarkFromCoordinates(first.latitude, first.longitude);
    } catch (e) {
      AppLogger.error('Placemark search failed: $e');
      return [];
    }
  }
}
