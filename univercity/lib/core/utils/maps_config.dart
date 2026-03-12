// ignore_for_file: constant_identifier_names
class MapsConfig {
  MapsConfig._();

  /// Google Maps / Places / Geocoding API anahtarı.
  /// flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY
  static const String apiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
}
