class SelectedLocation {
  final double latitude;
  final double longitude;
  final String? address;
  final String? placeName;

  const SelectedLocation({
    required this.latitude,
    required this.longitude,
    this.address,
    this.placeName,
  });

  /// Display-friendly label: placeName if available, otherwise address, otherwise coords.
  String get displayName =>
      placeName ?? address ?? '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'place_name': placeName,
      };

  factory SelectedLocation.fromJson(Map<String, dynamic> json) =>
      SelectedLocation(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        address: json['address'] as String?,
        placeName: json['place_name'] as String?,
      );
}
